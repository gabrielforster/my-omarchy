"""Expose UE 5.9's discovery tools even between editor sessions."""
import json
from pathlib import Path

from mcp import ClientSession, types
from mcp.client.streamable_http import streamable_http_client
from mcp.server.fastmcp import FastMCP

bridge = FastMCP("Unreal", host="127.0.0.1", port=51860,
                 stateless_http=True, json_response=True)
schema = Path(__file__).with_name("unreal-tools.json")
tools = [types.Tool.model_validate(t) for t in json.loads(schema.read_text())]


@bridge._mcp_server.list_tools()
async def list_tools():
    return tools


@bridge._mcp_server.call_tool()
async def call_tool(name, arguments):
    if name not in {t.name for t in tools}:
        raise ValueError("Unknown Unreal tool")
    # A new upstream session follows editor restarts. Never replay a mutation.
    connected = False
    try:
        async with streamable_http_client("http://127.0.0.1:51859/mcp") as (r, w, _):
            async with ClientSession(r, w) as editor:
                await editor.initialize()
                connected = True
                return await editor.call_tool(name, arguments)
    except Exception as exc:
        if connected:
            raise RuntimeError("Editor connection interrupted. Check project state before retrying.") from exc
        raise RuntimeError("Unreal is offline or starting. Open a project with Unreal Editor (MCP) and wait for the level to load.") from exc


if __name__ == "__main__":
    bridge.run(transport="streamable-http")

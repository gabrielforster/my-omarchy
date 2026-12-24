# Unreal Engine and Blender on Omarchy

Use Epic's [precompiled Linux build](https://dev.epicgames.com/documentation/unreal-engine/linux-development-quickstart-for-unreal-engine). This setup targets Blueprint projects and installs the editor for your user. Keep the engine and its ZIP outside Git.

## Prepare the machine

From the root of this repo, on an up-to-date Omarchy system, run

```sh
omarchy pkg add blender ffmpeg git-lfs vulkan-tools unzip libarchive
git lfs install --skip-repo
blender -b --factory-startup --python-expr 'import bpy; print(bpy.app.version_string)'
ffmpeg -version | head -1
git lfs version
vulkaninfo --summary
df -h "$HOME" "$HOME/Downloads"
```

Look for your physical GPU in the Vulkan output. On the RX 6600 this is
`AMD Radeon RX 6600 (RADV NAVI23)` with Mesa's `vulkan-radeon` package.
If missing on AMD, run `omarchy pkg add vulkan-radeon` and check again.
Use the matching driver for other GPUs. FFmpeg handles gameplay captures
and audio conversion. Blender handles models, UVs, rigs and animation.

## Install the editor

1. Sign in at [Epic's Linux downloads](https://www.unrealengine.com/en-US/linux)
   and review the license. Choose **Linux_Unreal_Engine_5.9.0.zip** (41.41 GB)
   to reproduce this version. Fab and Bridge are separate optional plugins.
   For an existing project, use its engine version.
2. Wait for the download to finish. Check the uncompressed size with
   `unzip -Z -t ~/Downloads/Linux_Unreal_Engine_5.9.0.zip`. Keep additional
   space for shader caches, projects and builds.
3. Run as your regular user from the repo root.

```sh
./game-dev/install-unreal ~/Downloads/Linux_Unreal_Engine_5.9.0.zip
"$HOME/.local/bin/unreal-editor"
```

The installer extracts into a temporary directory, checks for the editor,
then moves it under `~/.local/share/unreal-engine/<archive-name>/`. It adds
**Unreal Editor** to the application menu and links `~/.local/bin/unreal-editor`.
A different version gets its own folder and takes over both launchers.
Existing installation directories are preserved. To run an older version,
launch its `Engine/Binaries/Linux/UnrealEditor` directly.

## First project

Choose Games → Third Person → Blueprint, use Scalable quality and leave
ray tracing off for the first test. Save under `~/Unreal Projects`.
Let shader compilation finish, press Play, move around and press Esc.
If startup fails, run the command above in a terminal and inspect the
project's `Saved/Logs` directory. For C++ projects follow Epic's
[Linux toolchain instructions](https://dev.epicgames.com/documentation/unreal-engine/linux-development-quickstart-for-unreal-engine)
for the installed engine version.

In a new project directory, before adding assets, run

```sh
git init
git lfs install --local
git lfs track '*.uasset' '*.umap' '*.blend' '*.fbx' '*.wav'
printf '%s\n' /Binaries/ /DerivedDataCache/ /Intermediate/ /Saved/ >> .gitignore
git add .gitattributes .gitignore
```

Commit those files with the project. Keep Config, Content, Source (if present)
and the .uproject file in Git. Check your remote's LFS quota before pushing.

## Optional Unreal MCP for T3 Code

UE 5.9 includes Epic's experimental Model Context Protocol plugin. Install the
project picker and launcher after installing Unreal, from the repo root.

```sh
omarchy pkg add zenity uv
./game-dev/install-mcp-launcher
./game-dev/install-mcp-bridge
```

In T3 Code, add an enabled HTTP MCP server named `unreal` with URL
`http://127.0.0.1:51860/mcp`. Use the environment scope to share it across
projects. The local bridge starts at login and restarts on failure.

1. Create or save a project in the normal editor and close it.
2. Open **Unreal Editor (MCP)** from the application menu and select the
   trusted project. Alternatively run
   `unreal-editor-mcp "$HOME/Unreal Projects/MyGame/MyGame.uproject"`.
3. Wait for the level to load. Start a new T3 Code thread and ask the agent
   to call Unreal's `list_toolsets`. If disconnected, reconnect the MCP client
   after the editor finishes loading. Check the listener with
   `ss -ltnp 'sport = :51859'` and the project log under `Saved/Logs` for
   `LogModelContextProtocol`. Enable Model Context Protocol under Edit →
   Plugins if disabled, then restart via the MCP launcher.

The launcher enables MCP for that session on loopback. Local clients can
inspect and change the open project. Only open one MCP project at a time.
Closing the editor stops its listener on port 51859. The bridge on port
51860 keeps advertising the four UE 5.9 tool schemas in unreal-tools.json.
Calls connect to the editor on demand and report when no project is open.
Use the ordinary launcher for projects that should stay disconnected.

Check the bridge with `systemctl --user status unreal-mcp` and inspect logs
with `journalctl --user -u unreal-mcp -n 30`. To remove it from startup,
run `systemctl --user disable --now unreal-mcp` and disable the T3 entry too.

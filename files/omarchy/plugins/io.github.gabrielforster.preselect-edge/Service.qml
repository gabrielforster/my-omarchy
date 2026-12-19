import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// The i3 split indicator for Hyprland's dwindle preselect. Hyprland draws one
// border width all round a window, so the thick edge is a bar in a
// click-through overlay, laid over the window's border and the gap beside it.
//
// Driven entirely from ~/.config/hypr/bindings.lua, which knows when a preselect
// is pending and where the focused window is:
//   omarchy-shell io.github.gabrielforster.preselect-edge show <right|bottom> <x> <y> <w> <h> <monitor>
//   omarchy-shell io.github.gabrielforster.preselect-edge clear
// x/y are relative to the monitor, all in logical pixels.
Item {
  id: root

  // Injected by omarchy-shell when the service is created.
  property var shell: null
  property var manifest: null

  property string side: ""
  property string monitorName: ""
  property real winX: 0
  property real winY: 0
  property real winW: 0
  property real winH: 0

  // Fits in the 10px between two tiles without touching the neighbour's
  // 2px border.
  readonly property int thickness: 6

  function showEdge(side, x, y, w, h, monitor) {
    if (side !== "right" && side !== "bottom") return "bad side"
    var nums = [Number(x), Number(y), Number(w), Number(h)]
    for (var i = 0; i < nums.length; i++)
      if (!isFinite(nums[i])) return "bad geometry"
    root.winX = nums[0]
    root.winY = nums[1]
    root.winW = nums[2]
    root.winH = nums[3]
    root.monitorName = String(monitor)
    root.side = side
    return "ok"
  }

  ShellIpc {
    target: "io.github.gabrielforster.preselect-edge"

    function show(side: string, x: string, y: string, w: string, h: string, monitor: string): string {
      return root.showEdge(side, x, y, w, h, monitor)
    }
    function clear(): string { root.side = ""; return "ok" }
    function state(): string { return root.side === "" ? "none" : root.side }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData
      screen: modelData
      visible: root.side !== "" && modelData.name === root.monitorName
      color: "transparent"
      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      WlrLayershell.namespace: "io.github.gabrielforster.preselect-edge"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore
      // Never takes input: clicks go straight through to the windows.
      mask: Region {}

      Rectangle {
        x: root.side === "right" ? root.winX + root.winW : root.winX
        y: root.side === "right" ? root.winY : root.winY + root.winH
        width: root.side === "right" ? root.thickness : root.winW
        height: root.side === "right" ? root.winH : root.thickness
        radius: root.thickness / 2
        color: Commons.Color.accent
      }
    }
  }
}

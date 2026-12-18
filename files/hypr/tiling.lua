-- ---------------------------------------------------------------------------
-- Tiling as it behaved before Omarchy 4.5 (omarchy-settings 4.0.6).
--
-- Diffing the 4.0.6 and 4.5.0 defaults, the layout itself did not change:
-- still dwindle, preserve_split, force_split = 2, same gaps and borders.
-- What changed around it, and is put back here:
--
--   * resize_on_border went from false to true, with an 8px extended grab
--     area and a resize cursor on hover. Every border between two tiles
--     became a drag handle, so a click near the edge of a window resizes the
--     split instead of focusing/clicking into the window.
--   * The scratchpad (SUPER + S) lost its vertical slide animation.
--
-- The layout switching keys are unbound in bindings.lua, SUPER + 1..0 / Tab
-- live in workspaces.lua.
--
-- Loaded from hyprland.lua, after Omarchy's defaults. To go back to 4.5's
-- behaviour: remove `require("hypr.tiling")` there.
-- ---------------------------------------------------------------------------

hl.config({
  general = {
    resize_on_border = false,
    extend_border_grab_area = 0,
    hover_icon_on_border = false,
  },
})

hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "easeOutQuint", style = "slidevert" })

-- ---------------------------------------------------------------------------
-- Ported from the i3 config:
--   exec_always setxkbmap -layout us   -> kb_layout below
--   exec_always xset r rate 200 42     -> repeat_delay 200 / repeat_rate 42
-- (Omarchy's defaults were 250ms delay / 40 per second.)
-- Plus Brazilian ABNT2 as a second layout; Left Alt + Right Alt toggles.
-- ---------------------------------------------------------------------------
hl.config({
  input = {
    kb_layout = "us,br",
    kb_variant = ",abnt2",
    kb_options = "omarchy:shift_caps_compose,grp:alts_toggle",
    repeat_delay = 200,
    repeat_rate = 42,
  },
})

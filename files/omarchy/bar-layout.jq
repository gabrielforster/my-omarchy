# Insert the personal plugin widgets after omarchy.tray without disturbing
# anything else in the section, then push omarchy.monitor to the end.
# Idempotent: existing copies are stripped first, so re-running is a no-op.
.bar.layout.right = (
  ( .bar.layout.right
    | map(select(.id as $i | ($ids | index($i)) == null)) ) as $base
  | ( $base | to_entries
            | map(select(.value.id == "omarchy.tray"))
            | (.[0].key // -1) ) as $tray
  | $base[0:($tray+1)] + $entries + $base[($tray+1):]
)
| .bar.layout.right = (
    ( .bar.layout.right | map(select(.id != "omarchy.monitor")) )
  + ( .bar.layout.right | map(select(.id == "omarchy.monitor")) )
)
# The keyboard layout widget is a copy of Omarchy's with a keyboard icon. It
# takes the built-in one's place (or `omarchy plugin clone`'s), and like it,
# hides itself on single-layout keyboards.
| .bar.layout |= map_values(map(
    if .id == "omarchy.keyboard-layout" or (.id | endswith(".keyboard-layout"))
    then .id = "io.github.gabrielforster.keyboard-layout" else . end))
| if any(.bar.layout[][]; .id == "io.github.gabrielforster.keyboard-layout") then .
  else .bar.layout.right |= ([{"id":"io.github.gabrielforster.keyboard-layout"}] + .)
  end

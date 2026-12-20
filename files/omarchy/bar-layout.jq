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
# A bar can carry both (a clone switches the bar, a refresh brings the
# built-in back), so only the first one is kept.
| .bar.layout |= (to_entries
    | reduce .[] as $section ({seen: false, out: []};
        (reduce $section.value[] as $w ({seen: .seen, list: []};
          if ($w.id | test("(^|\\.)keyboard-layout$")) then
            if .seen then .
            else .seen = true | .list += [$w | .id = "io.github.gabrielforster.keyboard-layout"]
            end
          else .list += [$w]
          end)) as $r
        | .seen = $r.seen
        | .out += [{key: $section.key, value: $r.list}])
    | .out | from_entries)
| if any(.bar.layout[][]; .id == "io.github.gabrielforster.keyboard-layout") then .
  else .bar.layout.right |= ([{"id":"io.github.gabrielforster.keyboard-layout"}] + .)
  end

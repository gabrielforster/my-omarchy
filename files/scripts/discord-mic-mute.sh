#!/bin/bash
# Mute (1) or unmute (0) only Discord's microphone stream; other apps keep the mic.
state="${1:?usage: discord-mic-mute 1|0}"
pw-dump | python3 -c '
import json, sys
for o in json.load(sys.stdin):
    p = (o.get("info") or {}).get("props") or {}
    if p.get("media.class", "").startswith("Stream/Input/Audio") and \
       "discord" in str(p.get("application.process.binary", "")).lower():
        print(o["id"])' | while read -r id; do
  wpctl set-mute "$id" "$state"
done

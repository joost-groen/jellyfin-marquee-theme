#!/usr/bin/env bash
# Saves theme/marquee.css as the test server's Custom CSS (Dashboard › General › Branding).
set -euo pipefail
cd "$(dirname "$0")"
. ./.env
python3 - "$JF_TOKEN" ../theme/marquee.css <<'PY'
import json, sys, urllib.request
token, path = sys.argv[1], sys.argv[2]
base = "http://localhost:8097/System/Configuration/branding"
hdr = {"Authorization": f'MediaBrowser Token="{token}"', "Content-Type": "application/json"}
cfg = json.load(urllib.request.urlopen(urllib.request.Request(base, headers=hdr)))
cfg["CustomCss"] = open(path).read()
urllib.request.urlopen(urllib.request.Request(base, data=json.dumps(cfg).encode(), headers=hdr, method="POST"))
print("pushed", len(cfg["CustomCss"]), "chars")
PY

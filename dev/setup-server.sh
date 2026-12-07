#!/usr/bin/env bash
# Runs the first-start wizard on the local test server through the API and adds the sample libraries.
# The test login is written to dev/.env (local test values only).
set -euo pipefail
cd "$(dirname "$0")"
S=http://localhost:8097
if [ ! -f .env ]; then
  printf 'JF_USER=themetest\nJF_PASS=%s\n' "$(openssl rand -hex 12)" > .env
fi
. ./.env
H='Content-Type: application/json'
AUTH='MediaBrowser Client="theme-dev", Device="cli", DeviceId="theme-dev-cli", Version="1.0"'

curl -sf -X POST "$S/Startup/Configuration" -H "$H" -d '{"UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}'
curl -sf "$S/Startup/User" >/dev/null
curl -sf -X POST "$S/Startup/User" -H "$H" -d "{\"Name\":\"$JF_USER\",\"Password\":\"$JF_PASS\"}"
curl -sf -X POST "$S/Startup/RemoteAccess" -H "$H" -d '{"EnableRemoteAccess":true,"EnableAutomaticPortMapping":false}' || true
curl -sf -X POST "$S/Startup/Complete"

TOKEN=$(curl -sf -X POST "$S/Users/AuthenticateByName" -H "$H" -H "Authorization: $AUTH" \
  -d "{\"Username\":\"$JF_USER\",\"Pw\":\"$JF_PASS\"}" | python3 -c 'import sys,json;print(json.load(sys.stdin)["AccessToken"])')
echo "JF_TOKEN=$TOKEN" >> .env

A="Authorization: MediaBrowser Token=\"$TOKEN\""
curl -sf -X POST "$S/Library/VirtualFolders?name=Movies&collectionType=movies&paths=%2Fmedia%2FMovies&refreshLibrary=false" -H "$A" -H "$H" -d '{"LibraryOptions":{"EnableRealtimeMonitor":false,"MetadataSavers":[],"TypeOptions":[]}}'
curl -sf -X POST "$S/Library/VirtualFolders?name=Shows&collectionType=tvshows&paths=%2Fmedia%2FShows&refreshLibrary=true" -H "$A" -H "$H" -d '{"LibraryOptions":{"EnableRealtimeMonitor":false,"MetadataSavers":[],"TypeOptions":[]}}'
echo "server ready"

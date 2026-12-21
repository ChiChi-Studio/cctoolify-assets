#!/usr/bin/env bash
# Render every social header banner from banner-template.html with headless Chrome.
# Usage: banners/source/render-social-banners.sh   (outputs to banners/*.png)
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$(dirname "$SRC_DIR")"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
TEMPLATE="file://$SRC_DIR/banner-template.html"

# name | css width | css height | device scale | safe x,y,w,h (css px) | align | compact
# Safe areas keep copy clear of profile photos and platform crops.
SPECS=(
  "x-twitter-header-1500x500|1500|500|1|250,70,1000,330|left|0"
  "bluesky-banner-1500x500|1500|500|1|420,60,1030,380|left|0"
  "mastodon-header-1500x500|1500|500|1|420,60,1030,380|left|0"
  "linkedin-profile-banner-1584x396|1584|396|1|450,36,1090,324|left|0"
  "linkedin-company-cover-2256x382|1128|191|2|240,14,860,163|left|1"
  "facebook-cover-1640x624|820|312|2|132,30,556,252|left|0"
  "youtube-channel-banner-2560x1440|2560|1440|1|507,509,1546,423|left|0"
  "reddit-banner-1920x384|1920|384|1|140,32,1640,320|left|0"
  "discord-server-banner-1920x1080|960|540|2|60,50,840,440|center|0"
  "github-social-preview-1280x640|1280|640|1|80,60,1120,520|center|0"
  "og-image-1200x630|1200|630|1|75,59,1050,512|center|0"
)

for spec in "${SPECS[@]}"; do
  IFS='|' read -r name w h scale safe align compact <<<"$spec"
  IFS=',' read -r sx sy sw sh <<<"$safe"
  out="$OUT_DIR/$name.png"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=3000 \
    --allow-file-access-from-files --force-device-scale-factor="$scale" \
    --window-size="$w,$h" --screenshot="$out" \
    "$TEMPLATE?w=$w&h=$h&sx=$sx&sy=$sy&sw=$sw&sh=$sh&align=$align&compact=$compact" >/dev/null 2>&1
  echo "$(magick identify -format '%wx%h' "$out")  $name.png"
done

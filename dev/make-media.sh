#!/usr/bin/env bash
# Builds a small fake library (movies + shows with art and .nfo metadata) for testing the theme.
set -euo pipefail
cd "$(dirname "$0")/media"

clip() { # out color
  [ -f "$1" ] || ffmpeg -loglevel error -f lavfi -i "color=c=$2:s=640x360:d=20,format=yuv420p" \
    -f lavfi -i "sine=f=220:d=20" -shortest -c:v libx264 -preset ultrafast -c:a aac "$1"
}
art() { # out w h c0 c1 c2 type
  [ -f "$1" ] || ffmpeg -loglevel error -f lavfi -i "gradients=s=$2x$3:c0=$4:c1=$5:c2=$6:n=3:type=$7:speed=0:x0=$(( $2*3/4 )):y0=$(( $3/4 )):x1=0:y1=$3" \
    -frames:v 1 -update 1 "$1"
}

movie() { # title year runtime rating c0 c1 c2 plot
  local d="Movies/$1 ($2)"; mkdir -p "$d"
  clip "$d/$1 ($2).mp4" "$6"
  art "$d/poster.jpg" 600 900 "$7" "$5" "$6" radial
  art "$d/backdrop.jpg" 1920 1080 "$7" "$5" "$6" radial
  cat > "$d/movie.nfo" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<movie><title>$1</title><year>$2</year><runtime>$3</runtime><mpaa>$4</mpaa><rating>7.8</rating>
<plot>$8</plot><genre>Drama</genre><lockdata>true</lockdata></movie>
EOF
}

show() { # title year c0 c1 c2 plot
  local d="Shows/$1"; mkdir -p "$d"
  art "$d/poster.jpg" 600 900 "$5" "$3" "$4" radial
  art "$d/backdrop.jpg" 1920 1080 "$5" "$3" "$4" radial
  cat > "$d/tvshow.nfo" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<tvshow><title>$1</title><year>$2</year><mpaa>TV-14</mpaa><rating>8.4</rating>
<plot>$6</plot><genre>Drama</genre><genre>Mystery</genre><lockdata>true</lockdata></tvshow>
EOF
  for s in 1 2; do
    mkdir -p "$d/Season $s"
    for e in 1 2 3 4; do
      local f="$d/Season $s/$1 S0${s}E0${e}"
      clip "$f.mp4" "$4"
      art "$f-thumb.jpg" 640 360 "$5" "$3" "$4" linear
      cat > "$f.nfo" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<episodedetails><title>Chapter $e</title><season>$s</season><episode>$e</episode>
<plot>The tide turns again, and the island keeps one more secret.</plot><lockdata>true</lockdata></episodedetails>
EOF
    done
  done
}

movie "Paper Moons" 2025 112 PG 0x3A2E5C 0x0F0C1C 0xF6E7B4 "A night-shift printer starts finding tomorrow's headlines in the overnight run."
movie "The Cartographer" 2024 138 PG-13 0x5C3B1E 0x150D06 0xFFCF7A "An aging mapmaker charts one last coastline, and the family secret buried beneath it."
movie "Quiet Harbor" 2024 107 R 0x1E4B5C 0x06141A 0xBFE8F2 "A harbor town closes ranks when a stranger's boat drifts in with no one aboard."
movie "Midnight Ferry" 2023 99 PG-13 0x22264F 0x08091A 0xF2A541 "Seven passengers, one crossing, and a captain who will not say where they are going."
movie "Field Notes" 2025 118 PG 0x2F5C2E 0x0B170A 0xE8F5A8 "A botanist and her estranged son spend one season cataloguing a valley before it floods."
movie "Red Shift" 2022 125 R 0x5C1E24 0x170608 0xFF8A7A "An observatory picks up a signal that seems to be counting down."
movie "Low Orbit" 2024 131 PG-13 0x1B1F4A 0x07081A 0x8FA8FF "Two engineers stranded on a failing station have ninety minutes of air."

show "The Long Tide" 2023 0x2E4A6B 0x0E1622 0xF4A261 "A lighthouse keeper's daughter returns to the island she fled, where the tide has started leaving things behind."
show "Saltwater Kings" 2025 0x0F4C4A 0x06201F 0x9FE3C8 "Two rival fishing families fight over the last good water on the coast."
show "Ember Line" 2023 0x7A2B12 0x1C0905 0xFFB067 "A wildfire crew in the high desert works the longest summer on record."
echo done

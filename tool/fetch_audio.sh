#!/usr/bin/env bash
# Runs in CI: puts all 6236 ayahs into assets/audio as 16 kbps Opus.
set -euo pipefail
mkdir -p assets/audio
cat > /tmp/one.sh <<'X'
set -e
curl -fsSL --retry 5 --retry-all-errors -o /tmp/$1.mp3 https://everyayah.com/data/Abdul_Basit_Murattal_64kbps/$1.mp3
ffmpeg -nostdin -loglevel error -y -i /tmp/$1.mp3 -vn -ac 1 -c:a libopus -b:a 16k -application voip assets/audio/$1.ogg
rm /tmp/$1.mp3
X
python3 -c "
import json
for s in json.load(open('assets/quran/quran.json', encoding='utf-8')):
    for a in range(1, len(s['verses']) + 1):
        print(f\"{s['id']:03d}{a:03d}\")
" | xargs -P 8 -I{} bash /tmp/one.sh {}
n=$(ls assets/audio/*.ogg | wc -l)
echo "audio files: $n"
test "$n" -eq 6236
du -sh assets/audio

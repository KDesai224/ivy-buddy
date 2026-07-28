#!/usr/bin/env bash
#
# Uploads placeholder voice files and lesson images to the local MinIO bucket,
# at exactly the paths backend/src/IvyBuddy.Api/Data/SeedData.cs references.
#
# The point is to unblock the audio and image paths in the Flutter client before
# real IvyEdu assets land: every file here is a 1-second silence or a flat
# colour block, and all of them are expected to be replaced.
#
#   ./scripts/seed-assets.sh
#
set -euo pipefail

cd "$(dirname "$0")/.."

BUCKET=ivybuddy-assets
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

mkdir -p "$STAGING/audio" "$STAGING/images"

AUDIO=(
  plants-photosynthesis-narration
  plants-photosynthesis-correction
  english-present-tense-narration
  english-present-tense-correction
  numbers-sequences-narration
  numbers-sequences-correction
)

IMAGES=(
  plants-photosynthesis-leaf
  numbers-sequences-steps
)

python3 - "$STAGING" "${AUDIO[@]}" -- "${IMAGES[@]}" <<'PY'
import struct, sys, wave, zlib
from pathlib import Path

staging = Path(sys.argv[1])
split = sys.argv.index("--")
audio, images = sys.argv[2:split], sys.argv[split + 1:]

# 1 second of silence, 16-bit mono 22.05 kHz.
for name in audio:
    with wave.open(str(staging / "audio" / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(22050)
        w.writeframes(b"\x00\x00" * 22050)

def chunk(kind, payload):
    return (struct.pack(">I", len(payload)) + kind + payload
            + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))

# Flat mint 640x360 PNG, so a missing-image bug is visually distinct from a
# placeholder one.
W, H, RGB = 640, 360, b"\xdc\xef\xe0"
raw = b"".join(b"\x00" + RGB * W for _ in range(H))
png = (b"\x89PNG\r\n\x1a\n"
       + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0))
       + chunk(b"IDAT", zlib.compress(raw, 9))
       + chunk(b"IEND", b""))
for name in images:
    (staging / "images" / f"{name}.png").write_bytes(png)

print(f"staged {len(audio)} audio + {len(images)} image placeholders")
PY

docker compose run --rm --no-deps --entrypoint sh \
  --volume "$STAGING:/seed:ro" minio-init -c "
    mc alias set local http://minio:9000 dev devdevdev >/dev/null &&
    mc cp --recursive /seed/audio /seed/images local/$BUCKET/ &&
    mc ls --recursive local/$BUCKET
  "

echo
echo "Done. Spot-check:  curl -sI http://localhost:9000/$BUCKET/audio/${AUDIO[0]}.wav"

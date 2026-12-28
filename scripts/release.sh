#!/usr/bin/env bash
# Rilis APK U-Cek: baca versi dari pubspec.yaml, build, buat tag + GitHub Release,
# unggah aset bernama versi. Nama file dan tag selalu ikut versi, tidak diam di 1.0.0.
#
#   scripts/release.sh              # analyze + test + build + rilis
#   SKIP_BUILD=1 scripts/release.sh # pakai APK hasil build terakhir (tanpa build ulang)
#
# Versi: perbaikan naik patch (1.0.2), fitur baru naik minor (1.1.0).
# Naikkan juga versionCode (+3, +4, ...) supaya Android mengenali update.
set -euo pipefail

export PATH="$HOME/.local/flutter/bin:$PATH"
export JAVA_HOME="${JAVA_HOME:-$HOME/.local/jdk}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/.local/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"

cd "$(dirname "$0")/.."

VERSION=$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -1)
NAME=${VERSION%%+*}
CODE=${VERSION##*+}
TAG="v$NAME"
APK_SRC="build/app/outputs/flutter-apk/app-release.apk"
APK_OUT="../U-Cek-$TAG.apk"

REMOTE=$(git remote get-url origin)
SLUG=$(sed -E 's#(git@|https://)[^/:]+[:/]##; s#\.git$##' <<<"$REMOTE")
API="https://api.github.com/repos/$SLUG"

TOKEN=$(sed -n 's#.*://[^:]*:\([^@]*\)@github.com#\1#p' ~/.git-credentials | head -1)
[ -n "$TOKEN" ] || { echo "Token GitHub tidak ditemukan di ~/.git-credentials"; exit 1; }

echo "Rilis $TAG (versionCode $CODE) ke $SLUG"

if [ "${SKIP_BUILD:-0}" = "1" ]; then
  echo "SKIP_BUILD=1 — memakai $APK_SRC apa adanya"
else
  flutter analyze
  flutter test
  flutter build apk --release
fi
[ -f "$APK_SRC" ] || { echo "APK tidak ada: $APK_SRC"; exit 1; }
cp "$APK_SRC" "$APK_OUT"
echo "APK: $APK_OUT ($(stat -c%s "$APK_OUT") byte)"

if git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
  echo "Tag $TAG sudah ada — dilewati"
else
  git tag "$TAG"
  git push origin "$TAG"
fi

PREV=$(git describe --tags --abbrev=0 "$TAG^" 2>/dev/null || true)
if [ -n "$PREV" ]; then
  NOTES=$(git log --pretty='- %s' "$PREV..$TAG" | grep -v '^- chore:' || true)
else
  NOTES=$(git log --pretty='- %s' -n 20 "$TAG" | grep -v '^- chore:' || true)
fi

python3 - "$API" "$TAG" "$NOTES" > /tmp/ucek-release.json <<'PY'
import json, sys
api, tag, notes = sys.argv[1], sys.argv[2], sys.argv[3]
json.dump({"tag_name": tag, "name": f"U-Cek {tag}", "body": notes or f"Rilis {tag}"}, sys.stdout)
PY

echo "Membuat release $TAG"
RELEASE_ID=$(curl -sS -X POST \
  -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
  --data @/tmp/ucek-release.json "$API/releases" \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id") or "")')
[ -n "$RELEASE_ID" ] || { echo "Gagal membuat release $TAG (tag mungkin sudah punya release)"; exit 1; }

echo "Mengunggah $APK_OUT"
curl -sS -X POST \
  -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
  -H "Content-Type: application/vnd.android.package-archive" \
  --data-binary @"$APK_OUT" \
  "https://uploads.github.com/repos/$SLUG/releases/$RELEASE_ID/assets?name=$(basename "$APK_OUT")" \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print("aset:", d.get("name"), d.get("state"), d.get("browser_download_url"))'

echo "Selesai. Halaman terbaru: https://github.com/$SLUG/releases/latest"

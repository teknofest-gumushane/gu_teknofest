#!/usr/bin/env bash
# Firebase yerel emülatörlerini (Firestore, Auth, Storage, arayüz) başlatır.
#
#   bash tool/emulators.sh              # emülatörleri aç (varsa emulator-data'yı geri yükler)
#   bash tool/emulators.sh --no-import  # temiz veriyle aç (kayıtlı emulator-data'yı yükleme)
#
# Proje kimliği `demo-gu-teknofest`'tir; gerçek Firebase hesabına ya da projeye bağlanmaz.
# Veri kapanışta firebase/emulator-data/ altına yazılır (git'e girmez) ve sonraki açılışta
# geri yüklenir. Emülatör arayüzü: http://127.0.0.1:4000
# Gerekenler: Node LTS, Java JDK 21, `npm i -g firebase-tools` (ayrıntı: CONTRIBUTING.md).
# Çıkış kodu: 0 normal kapanış, 2 eksik araç ya da kullanım hatası.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
FIREBASE_DIR="$ROOT/firebase"
DATA_DIR="emulator-data"
PROJECT_ID="demo-gu-teknofest"

NO_IMPORT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --no-import) NO_IMPORT=1; shift ;;
    -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bilinmeyen argüman: $1" >&2; exit 2 ;;
  esac
done

MISSING=0
if ! command -v firebase >/dev/null 2>&1; then
  echo 'eksik araç: firebase CLI bulunamadı. Kurulum: Node LTS + `npm i -g firebase-tools` (CONTRIBUTING.md)' >&2
  MISSING=1
fi
if ! command -v java >/dev/null 2>&1; then
  echo 'eksik araç: java bulunamadı. Kurulum: Java JDK 21 (CONTRIBUTING.md)' >&2
  MISSING=1
fi
[ "$MISSING" = 1 ] && exit 2

if [ ! -f "$FIREBASE_DIR/firebase.json" ]; then
  echo "firebase/firebase.json bulunamadı: $FIREBASE_DIR" >&2
  exit 2
fi

cd "$FIREBASE_DIR"
ARGS=(emulators:start --project "$PROJECT_ID" "--export-on-exit=$DATA_DIR")
if [ "$NO_IMPORT" = 0 ] && [ -f "$DATA_DIR/firebase-export-metadata.json" ]; then
  ARGS+=("--import=$DATA_DIR")
fi

echo "▸ (firebase) firebase ${ARGS[*]}"
exec firebase "${ARGS[@]}"

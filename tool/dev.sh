#!/usr/bin/env bash
# Geliştirme: uygulamayı tarayıcıda çalıştırır.
#
#   bash tool/dev.sh                    # Chrome'da aç (ENV=mock: sahte veri, Firebase yok)
#   bash tool/dev.sh --env emulator     # Firebase emülatörüne bağlan (önce `bash tool/emulators.sh`)
#   bash tool/dev.sh --env prod         # gerçek Firebase projesine bağlan (dikkat: gerçek veri)
#   bash tool/dev.sh --port 5000        # sabit port (varsayılan: Flutter rastgele seçer)
#   bash tool/dev.sh --server           # tarayıcı açma; yalnızca web sunucusu (başka cihazdan bakmak için)
#   kalan argümanlar flutter run'a geçer, ör: bash tool/dev.sh --profile
#
# ENV değeri uygulamaya --dart-define=ENV=<değer> ile geçer; lib/core/env/app_environment.dart okur.
# --env emulator: http://127.0.0.1:4400/emulators yanıt vermiyorsa uyarıyla durur.
# --env prod: kökte .env.prod varsa --dart-define-from-file=.env.prod eklenir; yoksa App Check kapalı uyarısı yazar.
# Çalışırken: r = hot reload, R = hot restart, q = çık.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$ROOT"

ENV_NAME="mock"; PORT=""; DEVICE="chrome"
EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --env) ENV_NAME="${2:-}"; shift 2 || { echo "--env değer ister" >&2; exit 2; } ;;
    --port) PORT="${2:-}"; shift 2 || { echo "--port değer ister" >&2; exit 2; } ;;
    --server) DEVICE="web-server"; shift ;;
    -h|--help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) EXTRA+=("$1"); shift ;;
  esac
done

case "$ENV_NAME" in
  mock|emulator|prod) ;;
  *) echo "geçersiz --env: '$ENV_NAME' (mock | emulator | prod)" >&2; exit 2 ;;
esac
if [ -n "$PORT" ] && ! printf '%s' "$PORT" | grep -Eq '^[0-9]+$'; then echo "geçersiz --port: '$PORT'" >&2; exit 2; fi

HUB_URL="http://127.0.0.1:4400/emulators"
if [ "$ENV_NAME" = "emulator" ]; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "curl bulunamadı; emülatör hub adresi ($HUB_URL) denetlenemiyor." >&2
    exit 2
  fi
  if ! curl -fsS --max-time 2 "$HUB_URL" >/dev/null 2>&1; then
    echo 'Emülatör çalışmıyor: ayrı terminalde `bash tool/emulators.sh`' >&2
    exit 1
  fi
fi

ARGS=(-d "$DEVICE" "--dart-define=ENV=$ENV_NAME")
if [ "$ENV_NAME" = "prod" ]; then
  if [ -f "$ROOT/.env.prod" ]; then
    ARGS+=("--dart-define-from-file=.env.prod")
  else
    echo "uyarı: .env.prod bulunamadı; App Check kapalı derlenecek (.env.example dosyasından kopyalayabilirsin)." >&2
  fi
fi
[ -n "$PORT" ] && ARGS+=("--web-port=$PORT")
[ "$DEVICE" = "web-server" ] && ARGS+=("--web-hostname=0.0.0.0")

echo "▸ flutter run ${ARGS[*]} ${EXTRA[*]+${EXTRA[*]}}"
exec flutter run "${ARGS[@]}" ${EXTRA[@]+"${EXTRA[@]}"}

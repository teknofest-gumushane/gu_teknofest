#!/usr/bin/env bash
# Çalışan yerel Firebase emülatörlerine örnek veri, test hesapları ve demo görselleri yükler.
#
#   bash tool/seed_emulator.sh    # assets/mock/*.json, admin_accounts.json ve firebase/demo/images/
#
# Önce ayrı terminalde `bash tool/emulators.sh` çalıştırılmalıdır. Görseller Storage
# emülatörüne klasördeki yollarıyla yüklenir (kaynak ve lisanslar: firebase/demo/KAYNAKLAR.md).
# Betik yalnızca `demo-` önekli proje kimliği ve yerel adres (127.0.0.1 / localhost) ile
# çalışır; hiçbir belgeyi silmez (tekrar çalıştırılabilir) ve şifreleri çıktıya yazmaz.
# Gerekenler: Node.js 22+ ve curl (ayrıntı: CONTRIBUTING.md).
# Çıkış kodu: 0 başarılı, 1 emülatör kapalı ya da yazım hatası, 2 eksik araç / güvenlik / kullanım hatası.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
HUB_URL="http://127.0.0.1:4400/emulators"

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bilinmeyen argüman: $1" >&2; exit 2 ;;
  esac
done

MISSING=0
if ! command -v node >/dev/null 2>&1; then
  echo 'eksik araç: node bulunamadı. Kurulum: Node.js 22 LTS (CONTRIBUTING.md)' >&2
  MISSING=1
fi
if ! command -v curl >/dev/null 2>&1; then
  echo 'eksik araç: curl bulunamadı.' >&2
  MISSING=1
fi
[ "$MISSING" = 1 ] && exit 2

if ! curl -fsS --max-time 2 "$HUB_URL" >/dev/null 2>&1; then
  echo 'Emülatör çalışmıyor: `bash tool/emulators.sh`' >&2
  exit 1
fi

exec node "$ROOT/firebase/seed/seed.mjs"

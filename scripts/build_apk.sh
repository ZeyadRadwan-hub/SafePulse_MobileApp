#!/usr/bin/env bash
set -euo pipefail

api_base_url="${1:-${API_BASE_URL:-}}"
if [[ -z "$api_base_url" ]]; then
  echo "Usage: $0 https://<api-host>/api/v1 (or set API_BASE_URL)." >&2
  exit 1
fi

case "$api_base_url" in
  https://*) ;;
  *)
    echo "Release APKs require an HTTPS API_BASE_URL." >&2
    exit 1
    ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_dir="$script_dir/../mobile/safepulse_app"
cd "$app_dir"

flutter build apk --release "--dart-define=API_BASE_URL=$api_base_url"

apk_dir="build/app/outputs/flutter-apk"
if [[ ! -f "$apk_dir/app-release.apk" ]]; then
  echo "Flutter build completed without the expected release APK." >&2
  exit 1
fi

mv "$apk_dir/app-release.apk" "$apk_dir/Safe_Pulse.apk"
printf 'Release APK: %s/%s\n' "$app_dir" "$apk_dir/Safe_Pulse.apk"

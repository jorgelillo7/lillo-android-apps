#!/usr/bin/env bash
# Checks a release bundle before uploading it to Play: signing certificate, version, permissions,
# 16 KB page support of native libraries and the baseline profile. A bundle signed with the debug key
# (a release build without the app's keystore.properties) fails, since Play rejects it;
# --allow-debug lets it through, for a dry run without the upload key.
# Usage: scripts/verify-bundle.sh [--allow-debug] <path/to/app-release.aab>
set -euo pipefail
source "$(dirname "$0")/env.sh"
allow_debug=false
if [ "${1:-}" = --allow-debug ]; then allow_debug=true; shift; fi
aab="${1:?usage: verify-bundle.sh [--allow-debug] <app-release.aab>}"

echo "== File"
ls -lh "$aab" | awk '{print $5, $9}'

# keytool is forced to English: JDK 25 keytool crashes formatting some localized (e.g. Spanish) messages.
echo "== Signing certificate (must match the upload key registered in Play Console)"
certificate="$("$JAVA_HOME/bin/keytool" -J-Duser.language=en -printcert -jarfile "$aab" | grep -E "Owner|Serial|SHA1:|SHA256:")" || {
  echo "NOT SIGNED: run scripts/new-upload-key.sh <app> (docs/signing.md)"; exit 1; }
echo "$certificate"
if grep -q "Owner:.*CN=Android Debug" <<<"$certificate"; then
  echo "SIGNED WITH THE DEBUG KEY: Play rejects it. Put the app's keystore.properties in place and build again (docs/signing.md)"
  $allow_debug || exit 1
fi

# The bundle manifest is protobuf: repack it as a minimal APK so aapt2 can print it.
aapt2="$(ls -d "$ANDROID_HOME"/build-tools/*/aapt2 | sort -V | tail -1)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
unzip -q -j "$aab" base/manifest/AndroidManifest.xml base/resources.pb -d "$tmp"
(cd "$tmp" && zip -q manifest.apk AndroidManifest.xml resources.pb)
manifest="$("$aapt2" dump xmltree --file AndroidManifest.xml "$tmp/manifest.apk")"

echo "== Version"
echo "$manifest" | grep -oE '(versionCode|versionName)\([^)]*\)=[^ ]+' | sed -E 's/\([^)]*\)//'

echo "== Permissions"
permissions="$(echo "$manifest" | grep -A1 'E: uses-permission' | grep -oE '"[^"]+"' | tr -d '"' | sort -u || true)"
echo "${permissions:-none}"

echo "== Native libraries (Play warns about missing debug symbols if any)"
unzip -l "$aab" | awk '/\.so$/ {print $4}' | sed 's#.*/##' | sort -u

echo "== 16 KB pages (Play refuses updates without them from 1 Feb 2027)"
python3 "$(dirname "$0")/check_page_size.py" "$aab"

echo "== Baseline profile (precompiled startup; scripts/generate-baseline-profiles.sh)"
# grep without -q: with pipefail, -q's early exit fails unzip (SIGPIPE) and the check reads "none".
if unzip -l "$aab" | grep "BUNDLE-METADATA/com.android.tools.build.profiles/baseline.prof" >/dev/null; then
  echo "included"
else
  echo "none (apps with a baselineprofile module should have one)"
fi

#!/usr/bin/env bash
# Usage: check-version.sh <version>
#
# Checks, before the build starts, that the OPNsense repository still serves
# <version>. It only serves the newest hotfix: when one comes out between the
# bump PR and its merge, build.sh installs it and then refuses the image. This
# finds out in seconds, without using the FreeBSD runner.
#
# Exit codes: 0 the build can start (or upstream could not be read, build.sh
# still has the last word), 3 the repository serves another version.
set -euo pipefail
want="${1:?usage: check-version.sh <version>}"
here=$(cd "$(dirname "$0")" && pwd)
detect="${DETECT_SCRIPT:-$here/detect-upstream.sh}"

if ! served=$(bash "$detect") || [[ -z "$served" ]]; then
  echo "::warning::could not read the OPNsense repository, starting the build without this check"
  exit 0
fi

# Same rule as the check at the end of the update in build.sh.
case "$served" in
  "$want"|"$want"_*|"$want"p*)
    echo "OPNsense $served is served, building $want" ;;
  *)
    echo "::error::the OPNsense repository now serves $served, not $want: merge the refreshed bump PR instead"
    exit 3 ;;
esac

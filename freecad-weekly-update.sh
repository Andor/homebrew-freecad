#!/usr/bin/env bash

set -euo pipefail

api_url="https://api.github.com/repos/FreeCAD/FreeCAD/releases"
json=$(curl -fsSL "$api_url")

find_latest_asset() {
  local pattern=$1
  echo "$json" | jq -r --arg pattern "$pattern" '
    [
      .[]
      | select(.tag_name | test("^weekly-[0-9]{4}\\.[0-9]{2}\\.[0-9]{2}$"))
      | .tag_name as $tag
      | .assets[]?
      | select(.name | test($pattern))
      | {
          version: ($tag | sub("^weekly-"; "")),
          sha256: (.digest // "" | sub("^sha256:"; ""))
        }
    ]
    | sort_by(.version)
    | reverse
    | .[0]
  '
}

arm15=$(find_latest_asset "-macOS15-arm64\\.dmg$")
arm15_version=$(echo "$arm15" | jq -r '.version')
arm15_sha=$(echo "$arm15" | jq -r '.sha256')

arm11=$(find_latest_asset "-macOS11-arm64\\.dmg$")
arm11_version=$(echo "$arm11" | jq -r '.version')
arm11_sha=$(echo "$arm11" | jq -r '.sha256')

intel=$(find_latest_asset "-macOS10-x86_64\\.dmg$")
intel_version=$(echo "$intel" | jq -r '.version')
intel_sha=$(echo "$intel" | jq -r '.sha256')

echo "Latest ARM (macOS 15+) weekly: $arm15_version ($arm15_sha)"
echo "Latest ARM (macOS 11+) weekly: $arm11_version ($arm11_sha)"
echo "Latest Intel weekly:           $intel_version ($intel_sha)"

for val in "$arm15_version" "$arm15_sha" "$arm11_version" "$arm11_sha" "$intel_version" "$intel_sha"; do
  if [[ -z "$val" || "$val" == "null" ]]; then
    echo "Error: Failed to resolve version or SHA-256 from GitHub API." >&2
    exit 1
  fi
done

ARM15_VER="$arm15_version" ARM15_SHA="$arm15_sha" \
ARM11_VER="$arm11_version" ARM11_SHA="$arm11_sha" \
INTEL_VER="$intel_version" INTEL_SHA="$intel_sha" \
perl -0777 -i -pe '
  s/(if MacOS\.version >= :sequoia\s+version\s+")[^"]+("\s+sha256\s+")[^"]+(")/${1}$ENV{ARM15_VER}${2}$ENV{ARM15_SHA}${3}/ms;
  s/(else\s+version\s+")[^"]+("\s+sha256\s+")[^"]+(")/${1}$ENV{ARM11_VER}${2}$ENV{ARM11_SHA}${3}/ms;
  s/(on_intel do\s+version\s+")[^"]+("\s+sha256\s+")[^"]+(")/${1}$ENV{INTEL_VER}${2}$ENV{INTEL_SHA}${3}/ms;
' Casks/freecad@weekly.rb

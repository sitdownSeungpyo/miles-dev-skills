#!/bin/sh
# Check that the plugin version matches everywhere it is tracked:
#   template start marker, plugin.json, and both versions in marketplace.json.
# Usage: sh scripts/check-versions.sh [repo-root]   (exit 0 = in sync, 1 = mismatch/missing)
# POSIX sh + grep/sed only (macOS and Linux).

ROOT=${1:-$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)}
TEMPLATE="$ROOT/skills/orchestration-setup/templates/global-CLAUDE.md"
PLUGIN="$ROOT/.claude-plugin/plugin.json"
MARKET="$ROOT/.claude-plugin/marketplace.json"
VER_RE='[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*'
fail=0

for f in "$TEMPLATE" "$PLUGIN" "$MARKET"; do
  [ -f "$f" ] || { echo "missing file: $f"; exit 1; }
done

tpl=$(grep '^<!-- miles-orchestration:start v' "$TEMPLATE" | sed -n "s/^<!-- miles-orchestration:start v\($VER_RE\) -->.*/\1/p")
plg=$(grep '"version"' "$PLUGIN" | sed -n "s/.*\"version\"[[:space:]]*:[[:space:]]*\"\($VER_RE\)\".*/\1/p")
mkt=$(grep '"version"' "$MARKET" | sed -n "s/.*\"version\"[[:space:]]*:[[:space:]]*\"\($VER_RE\)\".*/\1/p")

count() { [ -z "$1" ] && echo 0 || printf '%s\n' "$1" | grep -c .; }

[ "$(count "$tpl")" -eq 1 ] || { echo "template: expected 1 versioned start marker, found $(count "$tpl")"; fail=1; }
[ "$(count "$plg")" -eq 1 ] || { echo "plugin.json: expected 1 version, found $(count "$plg")"; fail=1; }
[ "$(count "$mkt")" -eq 2 ] || { echo "marketplace.json: expected 2 versions, found $(count "$mkt")"; fail=1; }

ref=$plg
for v in $tpl $mkt; do
  [ "$v" = "$ref" ] || { echo "mismatch: plugin.json=$ref but found $v"; fail=1; }
done

echo "template=$(echo $tpl) plugin.json=$(echo $plg) marketplace.json=$(echo $mkt | tr ' ' ',')"
if [ "$fail" -ne 0 ]; then echo "FAIL: versions out of sync"; exit 1; fi
echo "OK: all versions = $ref"

#!/usr/bin/env bash
# Compare the resources of a deployed stack with those of its original template.
# Usage: check-drift.sh <stack-name> <yes|no> <template-file>
#   The second argument is whether drift is expected: "yes" fails without drift,
#   "no" fails on drift.
set -euo pipefail

STACK="${1:?stack name required}"
EXPECT="${2:?expected drift (yes|no) required}"
TEMPLATE="${3:?template file required}"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

echo "Checking drift for stack: $STACK (comparing against $TEMPLATE)"
aws cloudformation get-template \
	--stack-name "$STACK" \
	--query 'TemplateBody' \
	--output json | jq -r '.' >"$tmp_dir/deployed-$STACK.json"
jq -S '.Resources | keys | sort' "$TEMPLATE" >"$tmp_dir/original-resources.json"
jq -S '.Resources | keys | sort' "$tmp_dir/deployed-$STACK.json" >"$tmp_dir/deployed-resources.json"

if diff -q "$tmp_dir/original-resources.json" "$tmp_dir/deployed-resources.json" >/dev/null 2>&1; then
	echo "✓ No drift detected (resources match)"
	if [ "$EXPECT" = "yes" ]; then
		echo "✗ Expected changes but found none"
		echo "DEBUG: Original resources:"
		cat "$tmp_dir/original-resources.json"
		echo "DEBUG: Deployed resources:"
		cat "$tmp_dir/deployed-resources.json"
		exit 1
	fi
else
	echo "✓ Drift detected (resources differ)"
	echo "Resources in original template:"
	cat "$tmp_dir/original-resources.json"
	echo "Resources in deployed stack:"
	cat "$tmp_dir/deployed-resources.json"
	if [ "$EXPECT" = "no" ]; then
		echo "✗ Expected no changes but found drift"
		exit 1
	fi
fi

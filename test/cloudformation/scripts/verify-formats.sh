#!/usr/bin/env bash
# Verify that each deployed test stack keeps its template format:
# the JSON stacks stay JSON, the YAML stacks stay YAML.
set -euo pipefail

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

# fetch_first_char <stack-name> <out-file>
# Fetches the deployed template of a stack and prints its first character:
# "{" for JSON, something else for YAML.
fetch_first_char() {
	local stack="$1" out="$2"
	aws cloudformation get-template --stack-name "$stack" --query 'TemplateBody' --output json | jq -r '.' >"$out"
	head -c 1 "$out"
}

echo "=========================================="
echo "Verifying stack formats"
echo "=========================================="
echo "Checking JSON format stacks (CloudFormation-deployed)..."
for stack in CfnTeleportRefactorTest1 CfnTeleportImportTest1 CfnTeleportRenameTest1; do
	if [ "$(fetch_first_char "$stack" "$tmp_dir/$stack.txt")" = "{" ]; then
		echo "✅ $stack is JSON format"
	else
		echo "❌ $stack is NOT JSON format"
		exit 1
	fi
done
echo ""
echo "Checking YAML format stacks (AWS CLI-deployed)..."
for stack in CfnTeleportRefactorTest2 CfnTeleportImportTest2; do
	if [ "$(fetch_first_char "$stack" "$tmp_dir/$stack.txt")" = "{" ]; then
		echo "❌ $stack is JSON format (should be YAML)"
		exit 1
	else
		echo "✅ $stack is YAML format"
	fi
done
echo ""
echo "✅ All stacks have correct formats!"

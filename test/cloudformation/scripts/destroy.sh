#!/usr/bin/env bash
# Delete all CloudFormation test stacks.
set -euo pipefail

delete_stack() {
	local stack="$1"
	aws cloudformation delete-stack --stack-name "$stack" || true
	aws cloudformation wait stack-delete-complete --stack-name "$stack" || true
}

echo "Destroying Refactor Test Stacks..."
delete_stack CfnTeleportRefactorTest1
delete_stack CfnTeleportRefactorTest2
echo ""
echo "Destroying Import Test Stacks..."
delete_stack CfnTeleportImportTest1
delete_stack CfnTeleportImportTest2
echo ""
echo "Destroying Rename Test Stack..."
delete_stack CfnTeleportRenameTest1
echo ""
echo "Destroying Windows Test Stacks..."
delete_stack CfnTeleportWindowsTest1
delete_stack CfnTeleportWindowsTest2
echo ""
echo "✅ All test stacks destroyed"

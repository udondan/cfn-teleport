#!/usr/bin/env bash
# Deploy the CloudFormation test stacks the integration tests run against.
# Run only with an AWS account of your own that you can clean up.
set -euo pipefail

cd "$(dirname "$0")/.."

echo "=========================================="
echo "Deploying Refactor Test Stacks"
echo "=========================================="
echo "Deploying CfnTeleportRefactorTest1 (JSON)..."
aws cloudformation deploy \
	--template-file CfnTeleportRefactorTest1.json \
	--stack-name CfnTeleportRefactorTest1 \
	--capabilities CAPABILITY_NAMED_IAM \
	--parameter-overrides ParameterTableName=cfn-teleport-refactor-param-test \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "Deploying CfnTeleportRefactorTest2 (YAML)..."
aws cloudformation deploy \
	--template-file CfnTeleportRefactorTest2.yaml \
	--stack-name CfnTeleportRefactorTest2 \
	--parameter-overrides ParameterTableName=cfn-teleport-param-test \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "=========================================="
echo "Deploying Import Test Stacks"
echo "=========================================="
echo "Deploying CfnTeleportImportTest1 (JSON)..."
aws cloudformation deploy \
	--template-file CfnTeleportImportTest1.json \
	--stack-name CfnTeleportImportTest1 \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "Deploying CfnTeleportImportTest2 (YAML)..."
aws cloudformation deploy \
	--template-file CfnTeleportImportTest2.yaml \
	--stack-name CfnTeleportImportTest2 \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "=========================================="
echo "Deploying Rename Test Stack"
echo "=========================================="
echo "Deploying CfnTeleportRenameTest1 (JSON)..."
aws cloudformation deploy \
	--template-file CfnTeleportRenameTest1.json \
	--stack-name CfnTeleportRenameTest1 \
	--capabilities CAPABILITY_NAMED_IAM \
	--parameter-overrides QueueName=cfn-teleport-rename-test-queue \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "=========================================="
echo "Deploying Windows Test Stacks"
echo "=========================================="
echo "Deploying CfnTeleportWindowsTest1 (JSON)..."
aws cloudformation deploy \
	--template-file CfnTeleportWindowsTest1.json \
	--stack-name CfnTeleportWindowsTest1 \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""
echo "Deploying CfnTeleportWindowsTest2 (YAML)..."
aws cloudformation deploy \
	--template-file CfnTeleportWindowsTest2.yaml \
	--stack-name CfnTeleportWindowsTest2 \
	--tags ApplicationName=cfn-teleport-test \
	--no-fail-on-empty-changeset
echo ""

"$(dirname "$0")/verify-formats.sh"

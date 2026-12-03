#!/usr/bin/env bash
# Delete the resources the CloudFormation test stacks create, in case a failed
# cfn-teleport run left some behind outside a stack (the retain/import flow
# removes a resource from its stack before it re-imports it elsewhere).
#
# This only touches the exact resource types and names the templates in
# test/cloudformation/ create: S3 buckets, DynamoDB tables, the SQS queue and
# the EC2 key pairs. It never deletes EC2 instances, security groups or IAM
# roles, which the templates do not create. Run only in an account of your own.
set -uo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"

# S3 bucket names are "${AccountId}-<suffix>" (see the Fn::Sub in the templates).
BUCKET_SUFFIXES=(
	cfn-teleport-refactor-standalone
	cfn-teleport-refactor-test-1
	cfn-teleport-refactor-test-2
	cfn-teleport-standalone
	cfn-teleport-import-test-1
	cfn-teleport-import-test-2
	cfn-teleport-rename-test
	cfn-teleport-dependency-test
	cfn-teleport-windows-test
)

TABLES=(
	cfn-teleport-refactor-standalone
	cfn-teleport-refactor-test
	cfn-teleport-refactor-param-test
	cfn-teleport-param-test
	cfn-teleport-standalone
	cfn-teleport-import-test
	cfn-teleport-rename-test
	cfn-teleport-dependent-table
)

QUEUES=(
	cfn-teleport-rename-test-queue
)

KEY_PAIRS=(
	cfn-teleport-test
	cfn-teleport-test-refactor
)

for suffix in "${BUCKET_SUFFIXES[@]}"; do
	bucket="${ACCOUNT_ID}-${suffix}"
	if aws s3api head-bucket --bucket "$bucket" 2>/dev/null; then
		echo "Deleting bucket $bucket..."
		aws s3 rb "s3://${bucket}" --force || true
	fi
done

for table in "${TABLES[@]}"; do
	if aws dynamodb describe-table --table-name "$table" >/dev/null 2>&1; then
		echo "Deleting table $table..."
		aws dynamodb delete-table --table-name "$table" --output text >/dev/null || true
	fi
done

for queue in "${QUEUES[@]}"; do
	url="$(aws sqs get-queue-url --queue-name "$queue" --query QueueUrl --output text 2>/dev/null || true)"
	if [ -n "$url" ] && [ "$url" != "None" ]; then
		echo "Deleting queue $queue..."
		aws sqs delete-queue --queue-url "$url" || true
	fi
done

for key in "${KEY_PAIRS[@]}"; do
	if aws ec2 describe-key-pairs --key-names "$key" >/dev/null 2>&1; then
		echo "Deleting key pair $key..."
		aws ec2 delete-key-pair --key-name "$key" || true
	fi
done

echo "✅ Test resource cleanup complete"

# Security

## Reporting a vulnerability

Please report vulnerabilities privately through [GitHub security advisories](https://github.com/udondan/cfn-teleport/security/advisories/new), not in a public issue.

## Scope

cfn-teleport is a command line tool that changes CloudFormation stacks in your AWS account. It talks only to the CloudFormation API, with the credentials and region of the default AWS credential chain (environment variables, `~/.aws/config` and `~/.aws/credentials`, SSO, instance roles). It stores no credentials and sends nothing to other services.

What it does in your account:

- It reads stacks, their resources and templates (`ListStacks`, `DescribeStacks`, `ListStackResources`, `GetTemplate`, `GetTemplateSummary`, `ValidateTemplate`).
- In refactor mode (the default), it moves or renames resources with a stack refactor (`CreateStackRefactor`, `ExecuteStackRefactor`).
- In import mode, it sets `DeletionPolicy: Retain` on the resources, removes them from the source stack with `UpdateStack` and imports them into the target stack with an import change set. A failure between these steps can leave resources outside of any stack.
- Stack updates and change sets acknowledge `CAPABILITY_IAM`, `CAPABILITY_NAMED_IAM` and `CAPABILITY_AUTO_EXPAND`, so templates with IAM resources and macros are accepted without a further prompt.

It asks for confirmation before it changes a stack, unless `--yes` is given.

Files it writes:

- With `--export`, the templates go to `--out-dir` or the current directory.
- When a validation or a move fails, it saves the templates and an error context file to the current directory.

These files are created with the default permissions of your system. Templates can contain sensitive values, like parameter defaults or resource settings: keep them out of version control and review them before you share them.

Files it reads: templates given with `--source-template` and `--target-template`, and the migration spec given with `--migration-spec`.

## Verifying releases

`SHA256SUMS.txt` of each GitHub release lists the checksums of the binaries and is signed with the GPG key `F111A9BDD62F384A`:

```sh
gpg --verify SHA256SUMS.txt.asc SHA256SUMS.txt
sha256sum --check --ignore-missing SHA256SUMS.txt
```

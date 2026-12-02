# Contributing

## Setup

You need a stable Rust toolchain (rustup recommended). CI builds and tests on stable only. For the workflow linters, `mise.toml` pins actionlint, shellcheck and zizmor.

```sh
make build     # cargo build
make release   # cargo build --release
make lint      # cargo fmt -- --check and cargo clippy --all-targets -- -D warnings
```

CI fails on any clippy warning and on unformatted code. Run `cargo fmt` before you commit.

## Tests

The unit tests never call AWS:

- The tests in `src/` (`unit_tests.rs`, `aws_tests.rs`, `run_tests.rs`) run the CloudFormation helpers and the whole CLI flow against a fake CloudFormation client with scripted replies (`tests/support/`).
- `tests/cli.rs` runs the built binary against a fake CloudFormation API on localhost (`tiny_http`), in a pseudo terminal for the interactive prompts. It runs on Unix only.

```sh
cargo test --all
cargo test split_ids    # tests whose name contains split_ids
```

Do not use `make test` for this: after `cargo check` and `cargo test --all`, it deploys the CloudFormation test stacks to AWS (see below).

Every line a pull request changes must be covered by tests, as Codecov checks on pull requests. The coverage of the whole project may drop by at most 1 %. CI measures it with [cargo-llvm-cov](https://github.com/taiki-e/cargo-llvm-cov). To check it locally:

```sh
cargo llvm-cov --all --html   # report in target/llvm-cov/html
```

## Testing in AWS

`test/cloudformation/` holds the templates of the integration tests: stacks with S3 buckets, DynamoDB tables, EC2 key pairs and an SQS queue, in JSON and YAML. CI deploys them, runs the built binary against them in refactor, import, rename and export modes, and checks that JSON stacks stay JSON and YAML stacks stay YAML.

Run these only with an AWS account of your own that you can clean up, never with a production account. The commands use the AWS CLI with the credentials and region of your shell.

```sh
cd test/cloudformation
make deploy          # deploys the test stacks CfnTeleport*Test*
make verify-formats  # checks that each stack still has its template format
make DESTROY         # deletes the test stacks
```

Two targets in the root `Makefile` delete resources in the whole account and region, not only in the test stacks:

- `make test-clean-all` deletes every S3 bucket, DynamoDB table, running EC2 instance and security group tagged `ApplicationName=cfn-teleport-test`, the key pair `cfn-teleport-test` and the IAM role `cfn-teleport-test` with its instance profiles.
- `make test-reset` runs `make DESTROY` and then `make test-clean-all`.

CI runs the AWS tests in its own account, one run at a time. Pull requests from forks get no AWS credentials: they skip the queue and the AWS tests and only run the build jobs, so the required check fails for them.

## CI

On pull requests, the build and AWS test jobs only run if the pull request changes `src/`, `tests/`, `test/`, `Cargo.toml`, `Cargo.lock`, `build.rs`, `.cargo/`, the `Makefile`, `codecov.yml` or `.github/workflows/test.yml`. When the build or the tests start to depend on another file, add it to the `changes` filter in `test.yml`. CI also builds the Windows binary and checks its metadata, and runs actionlint, zizmor and qlty, which fails on new code smells compared to main.

CodeQL (`.github/workflows/codeql.yml`) runs from the Test workflow, one analysis per language, each only when its `codeql-<language>` filter matches. The `required` job covers it: an analysis fails on an open alert of severity `error` or of security severity high or above. Fix such an alert, or dismiss a false positive on GitHub with its reason (for example "used in tests"): a dismissed alert no longer blocks.

`src/supported_resource_types.rs` lists the resource types that CloudFormation can import. It is generated: the workflow `index-supported-resource-types.yml` updates it every day with a pull request. Do not edit it by hand.

## Code style

- Rust edition 2021, formatted with `cargo fmt`.
- Each step of the flow has its own module (`cli`, `stacks`, `selection`, `refactor`, `import`, `export`, ...). `src/main.rs` only declares the modules and starts `workflow::run_with`.
- Fallible functions return `Result<T, Box<dyn Error>>` and propagate errors with `?`. Errors for the user go to stderr with `eprintln!`, with context that helps to fix them.
- Prompts go through the `Prompter` of `src/prompt.rs`, so the tests can script the answers.
- New behavior gets tests: helpers in `unit_tests.rs`, API calls in `aws_tests.rs`, the CLI flow in `run_tests.rs`.
- When behavior or options change, update the README in the same pull request.

## Commits

Commit messages and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org):

- `feat:` and `fix:` only for changes to the tool that users get.
- `chore:` for tooling, CI, tests and development dependencies.
- `build(deps):` for updates of dependencies that ship to users, including lock file maintenance of `Cargo.lock`, since the binary is built from it.
- `docs:` for documentation only.

Pull requests are squash merged with their title as commit message, so the title must be a conventional commit too. `.github/workflows/pr-conventional-title.yml` checks it.

## Releases

release-please builds `CHANGELOG.md` and a draft release from the conventional commits on main. `release-please.yml` then calls `publish.yml`, which builds and tests the binaries for Linux, macOS and Windows, publishes the crate to crates.io, the Homebrew formula and the AUR package, attaches the binaries and the signed `SHA256SUMS.txt` to the release and publishes it.

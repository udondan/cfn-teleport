# AGENTS.md

Instructions for coding agents. `CLAUDE.md` is a symlink to this file.

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you change anything: its rules for setup, tests and commits apply to agents too.

Run `mise run hooks` before the first commit to install the git hooks, and never bypass them with `--no-verify`. CONTRIBUTING.md lists what they check.

## Architecture

- `src/main.rs` declares the modules, loads the AWS config (standard retries, 4 attempts) and calls `workflow::run_with`. On an error it prints the message and exits with `process::exit(1)`.
- `src/workflow.rs` runs the flow: pick stacks and resources, print the plan, confirm, then move or rename. `work_dir` is where export and debug files go by default; the tests pass a temporary directory.
- `src/refactor.rs` moves and renames with the stack refactor API, `src/import.rs` and `src/stack_update.rs` with the legacy flow (retain, remove, import change set).
- `src/move_checks.rs` validates the move before anything changes, `src/reference_updater/` rewrites `Ref`, `GetAtt`, `Sub` and `DependsOn` for renamed or moved resources.
- `src/template.rs` reads and writes templates in their original format. YAML goes through `src/cfn_yaml/`, vendored from CloudFormation Guard to keep the intrinsic function tags (see its `readme.md`).
- `src/export.rs` and `src/files.rs` write exported templates and the debug files after a failure.
- Templates are handled as `serde_json::Value`. Resource ID mappings are a `HashMap` of old to new logical ID (`new_logical_ids_map`).
- AWS calls run one after another with `.await`, no parallelism. Status polling uses `tokio::time::sleep` (`src/stack_update.rs`, `src/refactor.rs`).

## Patterns

- Interactive prompts use `dialoguer` behind the `Prompter` trait (`src/prompt.rs`). Without the CLI arguments, the tool falls back to prompts.
- Progress uses the `Spin` wrapper of `src/spinner.rs` (spinach), which only animates on a terminal (`IsTerminal`).
- `src/workflow.rs` (`stacks_error`) shows how an AWS error becomes a message for the user, for example for missing credentials.
- Test helpers live in `tests/support/` and are included into the crate with `#[path]` (`cfn_xml.rs`, `unit_support.rs` as `test_support`). The fake client answers with scripted `Reply` values in the order of the calls.

## Debugging

- `--yes` skips the prompts, `--export` writes the templates without changing a stack.

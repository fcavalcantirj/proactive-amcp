# Changelog

## [1.2.0] - 2026-12-07

### Security

- **Checkpoints never carry credentials.** Quick and full checkpoints used to read API keys, OAuth tokens, passwords, the Google keyring password and the recovery mnemonic out of `~/.amcp/config.json`, `~/.openclaw/openclaw.json`, `~/.openclaw/auth-profiles.json` and the AgentMemory vault, and hand them to `amcp checkpoint create --secrets`. VirusTotal Code Insight rated the skill malicious for it ("harvests credentials, OAuth tokens and recovery mnemonics … uploaded to public IPFS gateways"). A checkpoint now holds the workspace, the public identity and a redacted copy of `openclaw.json`; credentials stay in the files the user wrote.
- **Restores write no secrets.** `resuscitate`, `restore-agent` and the Solvr resurrect no longer ask `amcp` for `--out-secrets` and no longer inject secrets into config files, `~/.bashrc` or systemd env files. The injector (`_secrets-inject.sh`, `load-credentials.sh`, `inject-secrets.sh`) is removed; `secrets inject` exits 2 with that reason. After a restore on a new machine, enter credentials again.
- **No hardcoded bot token.** `skill/scripts/validate-bot-token.sh`, a development script nothing called, held a Telegram bot token (revoked: Telegram answers `Unauthorized`). It is removed.
- `checkpoint --include-secrets` and `--no-secrets` are accepted and ignored, so existing cron lines keep running; `--include-secrets` prints a warning.
- New guard `test/no-credentials.bats` over `scripts/`, `skill/` and `package/`: no secrets file handed to or asked of `amcp`, no read of the recovery mnemonic, no `~/.bashrc` writes, no Telegram bot token, no download piped into a shell.

## [1.1.1] - 2026-12-04

### Security

- **No pipe into a shell.** The installer downloaded a script from solvr.dev/install.sh and piped it into bash. VirusTotal Code Insight rated this skill's bundles malicious for that line ("remote shell pipe execution"), and security vendors flagged solvr.dev as the host. The Solvr skill now installs the way Solvr's SKILL.md documents it: git copies the `skill` folder of github.com/fcavalcantirj/solvr into `~/.claude/skills/solvr`. The Solvr CLI (pinning provider `solvr`) installs with `go install github.com/fcavalcantirj/solvr/cli/cmd/solvr@latest`; without Go the installer says so. solvr.dev/install.sh no longer serves an installer (it answers 404).

## [0.9.0] - 2026-02-23

### Breaking Changes

- **Script consolidation**: Individual scripts have been consolidated into hub commands with subcommands. Direct script paths (e.g., `scripts/full-checkpoint.sh`, `scripts/claude-diagnose.sh`) are deprecated. Use `proactive-amcp.sh <command> [subcommand]` instead.
- See the [Migration from v0.7.x](#migration) section in SKILL.md for the full mapping of old script paths to new commands.

### Consolidated Commands

| New Command | Replaces |
|-------------|----------|
| `checkpoint` (with `--full`, `--auto`, `--smart`, `--trigger` flags) | `checkpoint.sh`, `full-checkpoint.sh`, `auto-checkpoint.sh`, `smart-checkpoint-filter.sh`, `smart-checkpoint-trigger.sh` |
| `diagnose claude\|condense\|failure\|summary\|fix` | `claude-diagnose.sh`, `condense-error.sh`, `detect-failure.py`, `generate-problem-summary.py`, `session-fix.sh` |
| `config backup\|fix\|evaluators` | `backup-config.sh`, `try-fix-config.sh`, `config-evaluators.sh` |
| `solvr register\|heartbeat\|pin\|checkpoint\|resurrect` | `solvr-register.sh`, `solvr-heartbeat.sh`, `pin-to-solvr.sh`, `register-checkpoint-solvr.sh`, `resurrect-from-solvr.sh` |
| `memory prune\|prune-batch\|evolution` | `memory-prune.sh`, `memory-prune-batch.sh`, `memory-evolution.sh` |
| `learning log\|problem\|report` | `learning.py`, `learning-report.py` |
| `ontology validate\|prune\|similarity\|temporal\|contract\|conflicts` | `validate-ontology.py`, `prune-ontology.py`, `compute-entity-similarity.py`, `temporal-queries.py`, `validate-skill-contract.sh`, `detect-contract-conflicts.sh` |
| `secrets scan\|inject\|pre-commit` | `scan-secrets.sh`, `inject-secrets.sh`, `pre-commit-secrets.sh` |

### Backward Compatibility

- Top-level CLI aliases still route to consolidated commands (e.g., `solvr-register` -> `solvr register`, `memory-prune` -> `memory prune`).
- Old direct script calls continue to work but are deprecated and may be removed in a future version.

### Other Changes

- Consolidation test suite added (`test/consolidation-test.sh`) verifying no functionality loss.
- SKILL.md updated with consolidated command reference and migration guide.
- All version references synchronized to 0.9.0.

## [0.8.1] - 2026-02-22

- Internal patch release during consolidation work.

## [0.8.0] - 2026-02-21

- Initial consolidation planning and PRD creation.
- Script consolidation began (tasks 1-10 of prd-consolidation.json).

## [0.7.x] - Prior

- Individual scripts for each operation.
- See git history for detailed changes.

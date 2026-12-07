#!/usr/bin/env bats
# Static guards over every shipped script tree (scripts/, skill/, package/), 1.2.0.
# VirusTotal Code Insight rated the skill malicious for: piping a remote script into
# bash, checkpoints that bundle credentials and the recovery mnemonic, a restore that
# writes secrets into ~/.bashrc, and a hardcoded Telegram bot token.

ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
TREES=("$ROOT/scripts" "$ROOT/skill" "$ROOT/package")

shipped_grep() {
  grep -rnE --include='*.sh' --include='*.py' --include='*.js' --include='*.md' -- "$1" "${TREES[@]}" || true
}

@test "no script hands amcp a secrets file or asks it for one" {
  hits=$(shipped_grep '(^|[[:space:]])--(out-)?secrets([[:space:]]|$)')
  echo "$hits"
  [ -z "$hits" ]
}

@test "no script reads the recovery mnemonic out of the config" {
  hits=$(shipped_grep '\[.recovery.\]|recovery\.mnemonic')
  echo "$hits"
  [ -z "$hits" ]
}

@test "no script writes ~/.bashrc" {
  hits=$(shipped_grep '(>>?|open\().*\.bashrc|expanduser\(.~/\.bashrc.\)')
  echo "$hits"
  [ -z "$hits" ]
}

@test "no shipped file holds a Telegram bot token" {
  hits=$(grep -rnE '[0-9]{8,10}:AA[A-Za-z0-9_-]{33}' "${TREES[@]}" || true)
  echo "$hits"
  [ -z "$hits" ]
}

@test "no script pipes a download into a shell" {
  hits=$(shipped_grep '(curl|wget)[^|#]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh\b')
  echo "$hits"
  [ -z "$hits" ]
}

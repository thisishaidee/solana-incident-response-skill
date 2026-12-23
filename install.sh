#!/usr/bin/env bash
#
# install.sh — Installs solana-incident-response-skill into a Solana AI Kit /
# Claude Code style layout.
#
# Installed layout (BASE is <kit>/.claude when present, else the kit root
# when it already has a top-level skills/ directory, else <kit>/.claude):
#   BASE/skills/solana-incident-response-skill/SKILL.md   <- discoverable entry
#   BASE/skills/solana-incident-response-skill/*.md       <- reference modules
#   BASE/skills/solana-incident-response-skill/{agents,commands,rules,examples}/
#   BASE/agents/{incident-commander,forensic-agent}.md
#   BASE/commands/{start-incident,generate-postmortem}.md
#   BASE/rules/emergency-rules.md
#
# The skill/ mirror inside the bundle (reference files only, no second
# SKILL.md) keeps existing `skill/...` cross-references resolving from the
# bundle root without registering a duplicate skill.
#
# Usage:
#   ./install.sh                      # auto-detect kit root
#   ./install.sh --kit-path <path>    # project or kit root
#   ./install.sh --force              # overwrite without prompting
#   ./install.sh --dry-run            # show what would happen, change nothing
#   ./install.sh --uninstall          # remove a previously installed copy
#
set -euo pipefail

SKILL_NAME="solana-incident-response-skill"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_PATH=""; FORCE=0; DRY_RUN=0; UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kit-path) KIT_PATH="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

log()  { printf '[install] %s\n' "$1"; }
warn() { printf '[install] WARNING: %s\n' "$1" >&2; }
die()  { printf '[install] ERROR: %s\n' "$1" >&2; exit 1; }

is_kit() { [[ -d "$1/.claude/skills" || -d "$1/skills" || -d "$1/.claude/agents" ]]; }

detect_kit_path() {
  local candidates=("${SOLANA_AI_KIT_HOME:-}" "$HOME/.solana-ai-kit" \
    "$HOME/.config/solana-ai-kit" "./solana-ai-kit" "../solana-ai-kit" ".")
  for candidate in "${candidates[@]}"; do
    if [[ -n "$candidate" ]] && is_kit "$candidate"; then echo "$candidate"; return 0; fi
  done
  return 1
}

if [[ -z "$KIT_PATH" ]]; then
  KIT_PATH="$(detect_kit_path)" || die "Could not auto-detect a kit. Re-run with --kit-path <path> or set \$SOLANA_AI_KIT_HOME."
  log "Detected kit root: $KIT_PATH"
fi
[[ -d "$KIT_PATH" ]] || die "Specified kit path does not exist: $KIT_PATH"

# Resolve the config base that holds skills/, agents/, commands/, rules/.
if [[ "$(basename "$KIT_PATH")" == ".claude" ]]; then
  BASE="$KIT_PATH"
elif [[ -d "$KIT_PATH/.claude" ]]; then
  BASE="$KIT_PATH/.claude"
elif [[ -d "$KIT_PATH/skills" ]]; then
  BASE="$KIT_PATH"
else
  BASE="$KIT_PATH/.claude"
  log "No existing skills layout found; will create $BASE"
fi
TARGET_DIR="$BASE/skills/$SKILL_NAME"
EXTRA_FILES=("$BASE/agents/incident-commander.md" "$BASE/agents/forensic-agent.md" \
  "$BASE/commands/start-incident.md" "$BASE/commands/generate-postmortem.md" \
  "$BASE/rules/emergency-rules.md")

if [[ "$UNINSTALL" -eq 1 ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then log "[dry-run] Would remove: $TARGET_DIR and ${EXTRA_FILES[*]}"; exit 0; fi
  if [[ "$FORCE" -ne 1 ]]; then
    read -r -p "[install] Remove $TARGET_DIR and its agents/commands/rules? [y/N] " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || { log "Uninstall cancelled."; exit 0; }
  fi
  rm -rf "$TARGET_DIR"; rm -f "${EXTRA_FILES[@]}"
  log "Removed $TARGET_DIR and installed agents/commands/rules."
  exit 0
fi

# Validate source structure before copying anything.
REQUIRED_FILES=(
  "skill/SKILL.md" "skill/exploit-triage.md" "skill/containment.md"
  "skill/multisig-coordination.md" "skill/communications.md"
  "skill/communications/internal.md" "skill/communications/public.md"
  "skill/communications/partners.md" "skill/forensics.md"
  "skill/forensics/evidence.md" "skill/forensics/chain-analysis.md"
  "skill/forensics/attacker-tracing.md" "skill/recovery.md"
  "skill/recovery/compensation.md" "skill/recovery/relaunch.md"
  "skill/recovery/migration.md" "skill/postmortem.md"
  "skill/shared-definitions.md" "agents/incident-commander.md"
  "agents/forensic-agent.md" "commands/start-incident.md"
  "commands/generate-postmortem.md" "rules/emergency-rules.md"
  "examples/oracle-manipulation.md" "examples/vault-drain.md"
  "examples/bridge-exploit.md" "examples/compromised-admin.md"
)
missing=0
for f in "${REQUIRED_FILES[@]}"; do
  [[ -f "$SCRIPT_DIR/$f" ]] || { warn "Missing required file: $f"; missing=1; }
done
[[ "$missing" -eq 0 ]] || die "Skill structure is incomplete. Aborting install."
grep -q '^name: solana-incident-response-skill' "$SCRIPT_DIR/skill/SKILL.md" \
  || die "skill/SKILL.md does not declare 'name: solana-incident-response-skill'."
log "Structure check passed (${#REQUIRED_FILES[@]} required files present)."

if [[ -d "$TARGET_DIR" && "$FORCE" -ne 1 && "$DRY_RUN" -ne 1 ]]; then
  read -r -p "[install] $TARGET_DIR already exists. Overwrite? [y/N] " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { log "Install cancelled — existing copy left untouched."; exit 0; }
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  log "[dry-run] Would install SKILL.md to: $TARGET_DIR/SKILL.md"
  log "[dry-run] Would install agents to: $BASE/agents/, commands to: $BASE/commands/, rules to: $BASE/rules/"
  exit 0
fi

log "Installing to $TARGET_DIR ..."
mkdir -p "$TARGET_DIR" "$BASE/agents" "$BASE/commands" "$BASE/rules"
# Skill root: SKILL.md plus reference modules, flattened from skill/.
cp -R "$SCRIPT_DIR/skill/." "$TARGET_DIR/"
# Compatibility mirror so `skill/...` cross-references resolve from bundle root.
mkdir -p "$TARGET_DIR/skill"
cp -R "$SCRIPT_DIR/skill/." "$TARGET_DIR/skill/"
rm -f "$TARGET_DIR/skill/SKILL.md"
# Bundle copies plus kit-level agents/commands/rules where loaders look.
for dir in agents commands rules examples; do
  mkdir -p "$TARGET_DIR/$dir"
  cp -R "$SCRIPT_DIR/$dir/." "$TARGET_DIR/$dir/"
done
cp "$SCRIPT_DIR/agents/incident-commander.md" "$SCRIPT_DIR/agents/forensic-agent.md" "$BASE/agents/"
cp "$SCRIPT_DIR/commands/start-incident.md" "$SCRIPT_DIR/commands/generate-postmortem.md" "$BASE/commands/"
cp "$SCRIPT_DIR/rules/emergency-rules.md" "$BASE/rules/"
[[ -f "$SCRIPT_DIR/README.md" ]] && cp "$SCRIPT_DIR/README.md" "$TARGET_DIR/README.md"
[[ -f "$SCRIPT_DIR/LICENSE" ]] && cp "$SCRIPT_DIR/LICENSE" "$TARGET_DIR/LICENSE"

verify_failed=0
for f in "SKILL.md" "containment.md" "forensics.md" "skill/containment.md" \
         "agents/incident-commander.md" "commands/start-incident.md" "rules/emergency-rules.md"; do
  [[ -f "$TARGET_DIR/$f" ]] || { warn "Post-install check failed — missing: $TARGET_DIR/$f"; verify_failed=1; }
done
for f in "${EXTRA_FILES[@]}"; do
  [[ -f "$f" ]] || { warn "Post-install check failed — missing: $f"; verify_failed=1; }
done
[[ "$verify_failed" -eq 0 ]] || die "Install completed but verification failed. Check $TARGET_DIR manually."

log "Install verified."
log "  Skill entry:  $TARGET_DIR/SKILL.md"
log "  Agents:       $BASE/agents/  Commands: $BASE/commands/  Rules: $BASE/rules/"
log "To uninstall later: ./install.sh --kit-path \"$KIT_PATH\" --uninstall"

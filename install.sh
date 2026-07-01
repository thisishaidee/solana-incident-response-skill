#!/usr/bin/env bash
#
# install.sh — Installs solana-incident-response-skill into a local Solana AI Kit
# skills directory.
#
# What this script does:
#   1. Locates (or lets you specify) your Solana AI Kit root directory.
#   2. Validates this skill's structure before copying anything.
#   3. Copies skill/, agents/, commands/, and rules/ into the kit's expected layout.
#   4. Avoids clobbering an existing install without confirmation.
#   5. Verifies the install afterward and reports what was registered.
#
# Usage:
#   ./install.sh                      # auto-detect Solana AI Kit root
#   ./install.sh --kit-path <path>    # specify the kit root explicitly
#   ./install.sh --force              # overwrite an existing install without prompting
#   ./install.sh --dry-run            # show what would happen, change nothing
#   ./install.sh --uninstall          # remove a previously installed copy
#
set -euo pipefail

SKILL_NAME="solana-incident-response-skill"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

KIT_PATH=""
FORCE=0
DRY_RUN=0
UNINSTALL=0

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    --kit-path)
      KIT_PATH="$2"
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      grep '^#' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      echo "Run with --help for usage." >&2
      exit 1
      ;;
  esac
done

log()  { printf '[install] %s\n' "$1"; }
warn() { printf '[install] WARNING: %s\n' "$1" >&2; }
die()  { printf '[install] ERROR: %s\n' "$1" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Step 1 — Locate the Solana AI Kit root
# ---------------------------------------------------------------------------
detect_kit_path() {
  # Common locations, checked in order. First match wins.
  local candidates=(
    "${SOLANA_AI_KIT_HOME:-}"
    "$HOME/.solana-ai-kit"
    "$HOME/.config/solana-ai-kit"
    "./solana-ai-kit"
    "../solana-ai-kit"
  )
  for candidate in "${candidates[@]}"; do
    if [[ -n "$candidate" && -d "$candidate/skills" ]]; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

if [[ -z "$KIT_PATH" ]]; then
  log "No --kit-path provided, attempting auto-detection..."
  if KIT_PATH="$(detect_kit_path)"; then
    log "Detected Solana AI Kit root: $KIT_PATH"
  else
    die "Could not auto-detect a Solana AI Kit installation. Re-run with --kit-path <path>, or set \$SOLANA_AI_KIT_HOME."
  fi
fi

[[ -d "$KIT_PATH" ]] || die "Specified kit path does not exist: $KIT_PATH"
[[ -d "$KIT_PATH/skills" ]] || die "Specified kit path does not look like a Solana AI Kit root (missing skills/ directory): $KIT_PATH"

TARGET_DIR="$KIT_PATH/skills/$SKILL_NAME"

# ---------------------------------------------------------------------------
# Uninstall path
# ---------------------------------------------------------------------------
if [[ "$UNINSTALL" -eq 1 ]]; then
  if [[ ! -d "$TARGET_DIR" ]]; then
    log "Nothing to uninstall — $TARGET_DIR does not exist."
    exit 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[dry-run] Would remove: $TARGET_DIR"
    exit 0
  fi
  read -r -p "[install] Remove $TARGET_DIR ? This cannot be undone. [y/N] " confirm
  if [[ "$confirm" =~ ^[Yy]$ ]]; then
    rm -rf "$TARGET_DIR"
    log "Removed $TARGET_DIR"
  else
    log "Uninstall cancelled."
  fi
  exit 0
fi

# ---------------------------------------------------------------------------
# Step 2 — Validate this skill's structure before copying anything
# ---------------------------------------------------------------------------
log "Validating skill structure in $SCRIPT_DIR ..."

REQUIRED_FILES=(
  "skill/SKILL.md"
  "skill/exploit-triage.md"
  "skill/containment.md"
  "skill/multisig-coordination.md"
  "skill/communications.md"
  "skill/communications/internal.md"
  "skill/communications/public.md"
  "skill/communications/partners.md"
  "skill/forensics.md"
  "skill/forensics/evidence.md"
  "skill/forensics/chain-analysis.md"
  "skill/forensics/attacker-tracing.md"
  "skill/recovery.md"
  "skill/recovery/compensation.md"
  "skill/recovery/relaunch.md"
  "skill/recovery/migration.md"
  "skill/postmortem.md"
  "skill/shared-definitions.md"
  "agents/incident-commander.md"
  "agents/forensic-agent.md"
  "commands/start-incident.md"
  "commands/generate-postmortem.md"
  "rules/emergency-rules.md"
  "examples/oracle-manipulation.md"
  "examples/vault-drain.md"
  "examples/bridge-exploit.md"
  "examples/compromised-admin.md"
)

missing=0
for f in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$SCRIPT_DIR/$f" ]]; then
    warn "Missing required file: $f"
    missing=1
  fi
done
[[ "$missing" -eq 0 ]] || die "Skill structure is incomplete. Aborting install — fix missing files first."

# Sanity-check SKILL.md has frontmatter with a name field before treating it as valid.
if ! grep -q '^name: solana-incident-response-skill' "$SCRIPT_DIR/skill/SKILL.md"; then
  warn "skill/SKILL.md does not declare 'name: solana-incident-response-skill' in its frontmatter."
  warn "Proceeding anyway, but the kit may not register this skill correctly."
fi

log "Structure check passed (${#REQUIRED_FILES[@]} required files present)."

# ---------------------------------------------------------------------------
# Step 3 — Handle existing install
# ---------------------------------------------------------------------------
if [[ -d "$TARGET_DIR" ]]; then
  if [[ "$FORCE" -eq 1 ]]; then
    log "Existing install found at $TARGET_DIR — overwriting (--force given)."
  elif [[ "$DRY_RUN" -eq 1 ]]; then
    log "[dry-run] Existing install found at $TARGET_DIR — would prompt to overwrite."
  else
    read -r -p "[install] $TARGET_DIR already exists. Overwrite? [y/N] " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
      log "Install cancelled — existing copy left untouched."
      exit 0
    fi
  fi
fi

# ---------------------------------------------------------------------------
# Step 4 — Copy files into the kit's expected layout
# ---------------------------------------------------------------------------
if [[ "$DRY_RUN" -eq 1 ]]; then
  log "[dry-run] Would install to: $TARGET_DIR"
  log "[dry-run] Would copy: skill/ (incl. communications/, forensics/, recovery/ submodules) agents/ commands/ rules/ examples/ README.md LICENSE"
  exit 0
fi

log "Installing to $TARGET_DIR ..."
mkdir -p "$TARGET_DIR"

for dir in skill agents commands rules examples; do
  mkdir -p "$TARGET_DIR/$dir"
  cp -R "$SCRIPT_DIR/$dir/." "$TARGET_DIR/$dir/"
done

[[ -f "$SCRIPT_DIR/README.md" ]] && cp "$SCRIPT_DIR/README.md" "$TARGET_DIR/README.md"
[[ -f "$SCRIPT_DIR/LICENSE" ]] && cp "$SCRIPT_DIR/LICENSE" "$TARGET_DIR/LICENSE"

# ---------------------------------------------------------------------------
# Step 5 — Verify the install
# ---------------------------------------------------------------------------
log "Verifying installed files..."
verify_failed=0
for f in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$TARGET_DIR/$f" ]]; then
    warn "Post-install check failed — missing: $f"
    verify_failed=1
  fi
done

if [[ "$verify_failed" -eq 1 ]]; then
  die "Install completed but verification failed. Check $TARGET_DIR manually before relying on this skill."
fi

log "Install verified — all required files present at $TARGET_DIR."
log ""
log "Installed: $SKILL_NAME"
log "  skill/SKILL.md is the entry point; the kit should pick up its frontmatter"
log "  description and trigger phrases automatically on next load."
log ""
log "To uninstall later: ./install.sh --kit-path \"$KIT_PATH\" --uninstall"

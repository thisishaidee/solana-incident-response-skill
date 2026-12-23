#!/usr/bin/env python3
"""Lightweight repo validation: frontmatter, paths, license, safety rules.

Usage: python3 scripts/validate.py [repo-root]
Exits non-zero and prints every failure it finds.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
failures = []


def check(cond, msg):
    if not cond:
        failures.append(msg)


def read(rel):
    p = ROOT / rel
    check(p.is_file(), f"missing file: {rel}")
    return p.read_text(encoding="utf-8") if p.is_file() else ""


# License must exist, be non-empty, and match the claimed MIT license.
license_text = read("LICENSE")
check(len(license_text.strip()) > 100, "LICENSE is empty or too short")
check("MIT" in license_text, "LICENSE does not mention MIT")

# SKILL.md frontmatter: name matches, description present and within limits.
skill = read("skill/SKILL.md")
check(skill.startswith("---\n"), "skill/SKILL.md must start with frontmatter")
fm = skill.split("---", 2)[1] if skill.startswith("---") else ""
check(re.search(r"^name: solana-incident-response-skill$", fm, re.M) is not None,
      "SKILL.md name must be solana-incident-response-skill")
m = re.search(r"^description: (.+)$", fm, re.M)
check(m is not None and 0 < len(m.group(1)) <= 1024,
      "SKILL.md description missing or over 1024 chars")

# No bare, unscoped shell access pre-approved anywhere.
for rel in ["skill/SKILL.md", "agents/incident-commander.md", "agents/forensic-agent.md"]:
    text = read(rel)
    line = next((l for l in text.splitlines() if l.startswith("allowed-tools:")), "")
    check(bool(line), f"{rel}: missing allowed-tools")
    check(not re.search(r"(?<![\w(])bash(?![\w(])", line, re.I),
          f"{rel}: bare bash in allowed-tools: {line}")
    for scoped in re.findall(r"Bash\(([^)]*)\)", line):
        check(scoped.startswith("solana ") and
              not any(w in scoped for w in
                      ["transfer", "deploy", "close", "authorize", "keypair", "config"]),
              f"{rel}: shell scope is not read-only solana: Bash({scoped})")

# No placeholder clone URLs or template leftovers in install-facing files.
for rel in ["README.md", "install.sh"]:
    text = read(rel)
    for bad in ["your-username", "<username>", "github.com/OWNER", "TODO: replace"]:
        check(bad not in text, f"{rel}: placeholder left in file: {bad}")
check("github.com/thisishaidee/solana-incident-response-skill" in read("README.md"),
      "README.md: real clone URL missing")

# Every internal skill/agents/commands/rules/examples path reference resolves.
ref_re = re.compile(r"(?:skill|agents|commands|rules|examples)/[A-Za-z0-9_./-]+\.md")
for md in ROOT.rglob("*.md"):
    if ".git" in md.parts:
        continue
    for ref in sorted(set(ref_re.findall(md.read_text(encoding="utf-8")))):
        check((ROOT / ref).is_file(),
              f"{md.relative_to(ROOT)}: broken reference {ref}")

# Safety rules that must never regress.
rules = read("rules/emergency-rules.md").lower()
for phrase in ["private key", "seed phrase", "quorum", "fabricated",
                "unauthorized", "retaliatory"]:
    check(phrase in rules, f"emergency-rules.md: safety phrase missing: {phrase}")

# Installer must place SKILL.md at the skill root, not nested under skill/.
installer = read("install.sh")
check('cp -R "$SCRIPT_DIR/skill/." "$TARGET_DIR/"' in installer,
      "install.sh: does not flatten skill/ into the skill root")
check('"$BASE/agents/"' in installer and '"$BASE/commands/"' in installer,
      "install.sh: agents/commands not installed at kit level")

if failures:
    print("VALIDATION FAILED")
    for f in failures:
        print(" -", f)
    sys.exit(1)
print(f"Validation passed for {ROOT}")

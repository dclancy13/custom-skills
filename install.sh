#!/usr/bin/env bash
#
# Install custom skills by symlinking them into a target .claude/skills/ directory.
#
# Usage:
#   ./install.sh <target-skills-dir>
#
# Examples:
#   ./install.sh /path/to/project/.claude/skills
#   ./install.sh ~/.claude/skills

set -euo pipefail

TARGET_DIR="${1:-}"

if [ -z "$TARGET_DIR" ]; then
  echo "Usage: ./install.sh <target-skills-dir>"
  echo ""
  echo "Example: ./install.sh ~/.claude/skills"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$TARGET_DIR"

count=0
for skill_dir in "$SCRIPT_DIR"/*/; do
  skill_name="$(basename "$skill_dir")"

  # Skip the template folder
  if [ "$skill_name" = "_template" ]; then
    continue
  fi

  # Only install directories that contain a SKILL.md
  if [ ! -f "$skill_dir/SKILL.md" ]; then
    continue
  fi

  dest="$TARGET_DIR/$skill_name"

  if [ -e "$dest" ]; then
    echo "  skip: $skill_name (already exists at $dest)"
  else
    ln -s "$skill_dir" "$dest"
    echo "  link: $skill_name -> $dest"
    count=$((count + 1))
  fi
done

echo ""
echo "Done. Installed $count skill(s) into $TARGET_DIR"

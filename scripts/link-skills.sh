#!/usr/bin/env sh
# Link .agents/skills/<name> into .claude/skills/<name> so Claude Code can load them.
# Codex and Antigravity read AGENTS.md and .agents/skills directly and need no links.
# Only symlinks are replaced; real folders are never touched.
#
# Usage:
#   sh scripts/link-skills.sh           # create or repair links in <repo>/.claude/skills
#   sh scripts/link-skills.sh --user    # link into ~/.claude/skills instead
#   sh scripts/link-skills.sh --check   # report only, exit 1 on problems
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
src="$repo/.agents/skills"
dst="$repo/.claude/skills"
check=0
for arg in "$@"; do
  case "$arg" in
    --check) check=1 ;;
    --user) dst="$HOME/.claude/skills" ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

bad=0
if [ ! -d "$dst" ]; then
  if [ "$check" -eq 1 ]; then echo "[FAIL] missing folder $dst"; exit 1; fi
  mkdir -p "$dst"
fi

for dir in "$src"/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  target="$src/$name"
  link="$dst/$name"
  if [ -L "$link" ]; then
    if [ "$(readlink "$link")" = "$target" ]; then echo "[ OK ] $name"; continue; fi
    if [ "$check" -eq 1 ]; then echo "[FAIL] $name -> $(readlink "$link")"; bad=$((bad + 1)); continue; fi
    rm "$link"
  elif [ -e "$link" ]; then
    echo "[FAIL] $name: a real folder is in the way, left untouched"; bad=$((bad + 1)); continue
  elif [ "$check" -eq 1 ]; then
    echo "[FAIL] $name: not linked"; bad=$((bad + 1)); continue
  fi
  ln -s "$target" "$link"
  echo "[LINK] $name -> $target"
done

[ "$bad" -eq 0 ]

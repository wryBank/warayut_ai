#!/usr/bin/env bash
#
# Installs SPINE.
#
#   ./install.sh --global            link SPINE into ~/.claude/ (every project on this machine)
#   ./install.sh --project <path>    copy SPINE into <path>/.claude/ (shared through that repository)
#   --force                          replace items that already exist (the old ones are kept in a backup folder)
#
# Safe to re-run. Without --force, nothing that already exists is replaced.
#
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE=""
ALT_INSTRUCTIONS=""
TARGET=""
FORCE=0

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh --global [--force]
  ./install.sh --project <path> [--force]

  --global            Link SPINE.md, the profile template, lanes, agents and skills
                      into ~/.claude/. One copy for every project on this machine;
                      updating this checkout updates them all.
  --project <path>    Copy the same files into <path>/.claude/, so the project
                      carries its own copy and the team gets it through git.
  --force             Replace items that already exist. Each replaced item is
                      moved to .spine-backup-<timestamp>/ first.
  -h, --help          Show this help.
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --global)
      MODE="global"
      ;;
    --project)
      MODE="project"
      if [ $# -lt 2 ]; then
        echo "error: --project needs a path" >&2
        exit 2
      fi
      TARGET="$2"
      shift
      ;;
    --force)
      FORCE=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if [ -z "$MODE" ]; then
  usage >&2
  exit 2
fi

if [ "$MODE" = "global" ]; then
  DEST="$HOME/.claude"
  INSTRUCTIONS="$DEST/CLAUDE.md"
else
  if [ ! -d "$TARGET" ]; then
    echo "error: not a directory: $TARGET" >&2
    exit 2
  fi
  TARGET="$(cd "$TARGET" && pwd)"
  DEST="$TARGET/.claude"
  INSTRUCTIONS="$TARGET/CLAUDE.md"
  # A project may keep its instruction file inside .claude/ instead of at its root.
  if [ ! -e "$INSTRUCTIONS" ] && [ -e "$DEST/CLAUDE.md" ]; then
    INSTRUCTIONS="$DEST/CLAUDE.md"
  fi
  # When both files exist, a mention of SPINE.md in either one is enough.
  ALT_INSTRUCTIONS="$DEST/CLAUDE.md"
fi

BACKUP="$DEST/.spine-backup-$(date +%Y%m%d-%H%M%S)"
SKIPPED=0

# place <source> <destination> <label>
# Links (global) or copies (project) one file or directory.
place() {
  local src="$1" dst="$2" label="$3"

  if [ "$MODE" = "global" ] && [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "  ok      $label (already linked)"
    return
  fi
  if [ "$MODE" = "project" ] && [ -e "$dst" ] && [ ! -L "$dst" ] && diff -rq "$src" "$dst" >/dev/null 2>&1; then
    echo "  ok      $label (already up to date)"
    return
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ "$FORCE" -ne 1 ]; then
      echo "  skip    $label (already exists; re-run with --force to replace it)"
      SKIPPED=$((SKIPPED + 1))
      return
    fi
    mkdir -p "$BACKUP/$(dirname "$label")"
    mv "$dst" "$BACKUP/$label"
    echo "  backup  $label -> ${BACKUP#"$DEST"/}/$label"
  fi

  if [ "$MODE" = "global" ]; then
    ln -s "$src" "$dst"
    echo "  link    $label"
  else
    cp -R "$src" "$dst"
    echo "  copy    $label"
  fi
}

# place_each <subdirectory> <glob>
# Places every match of <glob> in $REPO/<subdirectory> into $DEST/<subdirectory>.
place_each() {
  local sub="$1" pattern="$2" item name

  if [ -L "$DEST/$sub" ]; then
    echo "  skip    $sub/ ($DEST/$sub is a link to $(readlink "$DEST/$sub"); it is managed elsewhere, add these there)"
    SKIPPED=$((SKIPPED + 1))
    return
  fi
  mkdir -p "$DEST/$sub"
  for item in "$REPO/$sub"/$pattern; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    place "$item" "$DEST/$sub/$name" "$sub/$name"
  done
}

echo "Installing SPINE ($MODE) from: $REPO"
echo "Into: $DEST"
echo

mkdir -p "$DEST"
place "$REPO/SPINE.md" "$DEST/SPINE.md" "SPINE.md"
place "$REPO/SPINE.profile.template.md" "$DEST/SPINE.profile.template.md" "SPINE.profile.template.md"
place_each lanes "*.md"
place_each agents "*.md"
place_each skills "*"

echo
# The instruction file is the user's own. It is created when missing and never edited.
if [ -e "$INSTRUCTIONS" ]; then
  if grep -q "SPINE.md" "$INSTRUCTIONS" 2>/dev/null ||
     { [ -e "$ALT_INSTRUCTIONS" ] && grep -q "SPINE.md" "$ALT_INSTRUCTIONS" 2>/dev/null; }; then
    echo "  ok      $(basename "$INSTRUCTIONS") already points at SPINE.md"
  else
    echo "  ACTION  add the contents of this file to $INSTRUCTIONS:"
    echo "            $REPO/CLAUDE.snippet.md"
  fi
else
  cp "$REPO/CLAUDE.snippet.md" "$INSTRUCTIONS"
  echo "  create  $(basename "$INSTRUCTIONS") (copied from CLAUDE.snippet.md; it is yours to edit)"
fi

if [ "$MODE" = "project" ]; then
  # Per-task state must not be committed.
  if [ -f "$TARGET/.gitignore" ] && grep -qxF ".STATE/" "$TARGET/.gitignore"; then
    echo "  ok      .gitignore already ignores .STATE/"
  else
    printf '\n# SPINE per-task state\n.STATE/\n' >> "$TARGET/.gitignore"
    echo "  add     .STATE/ to .gitignore"
  fi

  if [ -e "$DEST/SPINE.profile.md" ]; then
    echo "  ok      profile found: .claude/SPINE.profile.md"
  else
    echo "  NEXT    this project has no profile yet. Run /onboard-me in it,"
    echo "          or copy .claude/SPINE.profile.template.md to .claude/SPINE.profile.md and fill it in."
  fi
else
  echo "  NEXT    each project needs a profile at <project>/.claude/SPINE.profile.md."
  echo "          Run /onboard-me in a project to have it written."
fi

echo
if [ "$SKIPPED" -gt 0 ]; then
  echo "Done, with $SKIPPED item(s) skipped. See the lines marked 'skip' above."
else
  echo "Done."
fi
echo "Optional: a reminder hook before every code edit. See hooks/spine-reminder.json and README.md."

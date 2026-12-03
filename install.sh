#!/usr/bin/env bash
# agent skill一站式安装 — one-click installer
#
# Usage:
#   curl -sSL https://raw.githubusercontent.com/boran20070110/agent-skill-install/main/install.sh | bash
#   bash install.sh [--with-concat] [--skill-dir DIR]
#
# Env:
#   SKILL_DIR       target custom-skills dir (default ~/workspace/custom-skills)
#   CONNECTOR_DIR   target custom-connectors dir (default ~/workspace/custom-connectors)
#
# Rules:
#   - Idempotent: a skill whose SKILL.md already exists is skipped.
#   - Repo addresses are pinned in skills.json (single source of truth).
#     Never live-search GitHub for a skill — same-name repos exist and
#     search picks the wrong one.
#   - Every install is verified (SKILL.md present afterwards).
#   - Exit non-zero if any requested skill fails verification.
set -u

SKILL_DIR="${SKILL_DIR:-$HOME/workspace/custom-skills}"
CONNECTOR_DIR="${CONNECTOR_DIR:-$HOME/workspace/custom-connectors}"
WITH_CONCAT=0
MANIFEST_URL="https://raw.githubusercontent.com/boran20070110/agent-skill-install/main/skills.json"
SCRIPT_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
MANIFEST="$SCRIPT_DIR/skills.json"
TMPDIR_WORK="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMPDIR_WORK"' EXIT

# ---------- args ----------
while [ $# -gt 0 ]; do
  case "$1" in
    --with-concat) WITH_CONCAT=1; shift ;;
    --skill-dir)
      if [ "$#" -lt 2 ] || [[ "$2" == --* ]] || [ -z "$2" ]; then
        echo "FAIL: --skill-dir requires a directory." >&2
        exit 2
      fi
      SKILL_DIR="$2"; shift 2 ;;
    --skill-dir=*) SKILL_DIR="${1#--skill-dir=}"; shift ;;
    -h|--help)
      echo "Usage: bash install.sh [--with-concat] [--skill-dir DIR]"
      echo "  --with-concat   also build Concat from source (needs Rust/cargo, slow)"
      echo "  --skill-dir DIR install target (default ~/workspace/custom-skills)"
      exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

# ---------- deps ----------
command -v git >/dev/null 2>&1 || { echo "FAIL: git not found — install git first." >&2; exit 1; }
if python3 -c 'import sys; sys.exit(sys.version_info.major != 3)' >/dev/null 2>&1; then
  PYTHON=python3
elif python -c 'import sys; sys.exit(sys.version_info.major != 3)' >/dev/null 2>&1; then
  PYTHON=python
else
  echo "FAIL: Python 3 not found — install Python 3 and add it to PATH." >&2
  exit 1
fi

# ---------- manifest ----------
if [ ! -f "$MANIFEST" ]; then
  echo "skills.json not found next to the script — downloading it..."
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$MANIFEST_URL" -o "$TMPDIR_WORK/skills.json" || { echo "FAIL: could not download skills.json" >&2; exit 1; }
  else
    echo "FAIL: skills.json missing and curl not found." >&2; exit 1
  fi
  MANIFEST="$TMPDIR_WORK/skills.json"
fi
mkdir -p "$SKILL_DIR" || exit 1

# ---------- helpers ----------
# clone_skill <repo> <subdir> <dest>
# subdir "." means the repo root IS the skill — copy everything except .git.
clone_skill() {
  local repo="$1" subdir="$2" dest="$3"
  local clone="$TMPDIR_WORK/clone"
  rm -rf "$clone"
  if [ "$subdir" = "." ]; then
    git clone --depth 1 --quiet "$repo" "$clone" 2>"$TMPDIR_WORK/git.err" || { cat "$TMPDIR_WORK/git.err" >&2; return 1; }
    rm -rf "$clone/.git" || return 1
    mkdir -p "$dest" || return 1
    cp -a "$clone/." "$dest/" || return 1
  else
    git clone --depth 1 --filter=blob:none --sparse --quiet "$repo" "$clone" 2>"$TMPDIR_WORK/git.err" || { cat "$TMPDIR_WORK/git.err" >&2; return 1; }
    git -C "$clone" sparse-checkout set "$subdir" 2>"$TMPDIR_WORK/git.err" || { cat "$TMPDIR_WORK/git.err" >&2; return 1; }
    [ -f "$clone/$subdir/SKILL.md" ] || { echo "SKILL.md not found at $subdir in $repo" >&2; return 1; }
    mkdir -p "$dest" || return 1
    cp -a "$clone/$subdir/." "$dest/" || return 1
  fi
  rm -rf "$clone"
  return 0
}

# write_skill_yaml <dir> <name> <title> — only if skill.yaml is missing.
write_skill_yaml() {
  local dir="$1" name="$2" title="$3"
  [ -f "$dir/skill.yaml" ] && return 0
  printf 'name: %s\ntitle: "%s"\ninclude_in_prompt: true\n' "$name" "$title" > "$dir/skill.yaml"
}

# minimal SKILL.md for muse-video-prompts (its repo is a data library, no SKILL.md).
write_prompts_skill_md() {
  local dir="$1"
  [ -f "$dir/SKILL.md" ] && return 0
  cat > "$dir/SKILL.md" <<'EOF'
# muse-video-prompts — 视频提示词库

205 条真实跑通过的视频提示词，分 13 类，数据在 `data/prompts.json`。

分类（条数）：boyfriend-pov 39、multi-shot-reference 31、selfie-vlog 28、period-historical 23、dance 14、fantasy-animation 14、fashion-portrait 12、one-liners 12、long-form 11、documentary-landscape 9、transitions 5、cinematic-story 5、asmr 2。其中 74 条需要一张参考图。

用法：按主题挑提示词，交给视频生成流程（见「工作流」）。不会写提示词就从这里挑。
EOF
}

# ---------- install loop ----------
# Python prints one line per skill: name|subdir|method|title|repo (non-optional only).
SKILL_DATA=$("$PYTHON" -X utf8 - "$MANIFEST" <<'PYEOF'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as manifest:
    m = json.load(manifest)
for s in m["skills"]:
    if s.get("optional"):
        continue
    print("|".join([s["name"], str(s.get("subdir") or "."), s["method"], s["title"], s["repo"]]))
PYEOF
) || { echo "FAIL: could not read skills.json." >&2; exit 1; }
SKILL_DATA=${SKILL_DATA//$'\r'/}
[ -n "$SKILL_DATA" ] || { echo "FAIL: skills.json contains no default skills." >&2; exit 1; }
mapfile -t SKILL_LINES <<< "$SKILL_DATA"
TOTAL=${#SKILL_LINES[@]}
PASS=0; SKIP=0; FAIL=0; FAILED_NAMES=""

echo "agent skill一站式安装 — installing $TOTAL skills into $SKILL_DIR"
i=0
for line in "${SKILL_LINES[@]}"; do
  i=$((i + 1))
  IFS='|' read -r name subdir method title repo <<< "$line"
  dest="$SKILL_DIR/$name"

  if [ -f "$dest/SKILL.md" ]; then
    echo "[$i/$TOTAL] $name ... SKIP (already installed)"
    SKIP=$((SKIP + 1))
    continue
  fi

  echo "[$i/$TOTAL] $name ... installing from $repo"
  if ! clone_skill "$repo" "$subdir" "$dest"; then
    echo "[$i/$TOTAL] $name ... FAIL (clone/copy failed)"
    FAIL=$((FAIL + 1)); FAILED_NAMES="$FAILED_NAMES $name"
    continue
  fi

  # muse-video-prompts has no SKILL.md upstream — write one.
  if [ "$name" = "muse-video-prompts" ]; then
    write_prompts_skill_md "$dest"
  fi
  write_skill_yaml "$dest" "$name" "$title"

  # x_post_fetch also needs its connector files (registration itself is manual).
  if [ "$name" = "x_post_fetch" ]; then
    ctmp="$TMPDIR_WORK/conn"
    rm -rf "$ctmp"
    if git clone --depth 1 --filter=blob:none --sparse --quiet "$repo" "$ctmp" 2>/dev/null \
       && git -C "$ctmp" sparse-checkout set "workspace/custom-connectors/custom.x_thread" 2>/dev/null \
       && [ -f "$ctmp/workspace/custom-connectors/custom.x_thread/CONNECTOR.md" ] \
       && mkdir -p "$CONNECTOR_DIR" \
       && cp -a "$ctmp/workspace/custom-connectors/custom.x_thread" "$CONNECTOR_DIR/"; then
      echo "  note: custom.x_thread connector files copied to $CONNECTOR_DIR/custom.x_thread — register the connector in Muse manually, the script cannot do it."
    else
      echo "  note: connector files not copied (clone issue) — copy workspace/custom-connectors/custom.x_thread from $repo manually."
    fi
    rm -rf "$ctmp"
  fi

  if [ -f "$dest/SKILL.md" ]; then
    echo "[$i/$TOTAL] $name ... OK"
    PASS=$((PASS + 1))
  else
    echo "[$i/$TOTAL] $name ... FAIL (SKILL.md missing after install)"
    FAIL=$((FAIL + 1)); FAILED_NAMES="$FAILED_NAMES $name"
  fi
done

# ---------- per-skill dependency warnings (checked, never blocking) ----------
if ! command -v google-chrome >/dev/null 2>&1 && ! command -v chromium >/dev/null 2>&1 && ! command -v chromium-browser >/dev/null 2>&1; then
  echo "WARNING: no Chrome found — huashu-motion's om render/check/still needs a local Chrome."
fi
if ! command -v blender >/dev/null 2>&1; then
  echo "WARNING: no Blender found — paper-vinyl needs Blender 5.3 + FFmpeg to run (skill files are installed, the runtime is not)."
fi
echo "NOTE: ohmygame-studio needs your own model key (Claude Code / Codex / OpenCode) to run OhMyGame."
echo "NOTE: Concat is skipped by default — re-run with --with-concat to build it from source (needs Rust/cargo, slow)."

# ---------- Concat (optional, behind --with-concat) ----------
CONCAT_STATUS="skipped"
if [ "$WITH_CONCAT" = "1" ]; then
  echo "--- Concat (optional) ---"
  if ! command -v cargo >/dev/null 2>&1; then
    echo "Concat ... FAIL (cargo not found — install Rust from https://rustup.rs first)"
    CONCAT_STATUS="FAIL (no cargo)"
  else
    CONCAT_SRC="$HOME/workspace/concat"
    if [ -d "$CONCAT_SRC/.git" ]; then
      echo "Concat repo already at $CONCAT_SRC — reusing it."
    else
      echo "Cloning Concat..."
      git clone --depth 1 --quiet "https://github.com/jub0t/Concat" "$CONCAT_SRC" || { echo "Concat ... FAIL (clone failed)"; CONCAT_STATUS="FAIL (clone)"; }
    fi
    if [ "$CONCAT_STATUS" = "skipped" ]; then
      echo "Building Concat (debug, may take a while)..."
      if (cd "$CONCAT_SRC" && cargo build --quiet 2>"$TMPDIR_WORK/cargo.err"); then
        if [ -x "$CONCAT_SRC/target/debug/concat-cli" ] && "$CONCAT_SRC/target/debug/concat-cli" --version >/dev/null 2>&1; then
          echo "Concat ... OK ($CONCAT_SRC/target/debug/concat-cli)"
          CONCAT_STATUS="OK"
        else
          echo "Concat ... FAIL (binary missing or --version failed)"
          CONCAT_STATUS="FAIL (binary)"
        fi
      else
        echo "Concat ... FAIL (cargo build failed; see above)"
        cat "$TMPDIR_WORK/cargo.err" >&2
        CONCAT_STATUS="FAIL (build)"
      fi
    fi
  fi
fi

# ---------- summary ----------
echo "---"
echo "installed: $PASS passed, $SKIP skipped, $FAIL failed (of $TOTAL)"
[ -n "$FAILED_NAMES" ] && echo "failed:$FAILED_NAMES"
echo "Concat: $CONCAT_STATUS"
echo "target: $SKILL_DIR"

if [ "$FAIL" -gt 0 ]; then
  echo "RESULT: FAILED — fix the failures above and re-run (already-installed skills are skipped)."
  exit 1
fi
if [ "$WITH_CONCAT" = "1" ] && [ "${CONCAT_STATUS#FAIL}" != "$CONCAT_STATUS" ]; then
  echo "RESULT: FAILED — Concat was requested but did not build."
  exit 1
fi
echo "RESULT: OK — all requested skills installed and verified."
exit 0

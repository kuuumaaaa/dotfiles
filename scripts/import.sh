#!/usr/bin/env bash
# Mac に今ある設定を chezmoi に初回取り込みする。
# ホーム側のファイルは変更しない(リポジトリ側にコピーするだけ)。
#
# 使い方(chezmoi init のあとに一度だけ):
#   ~/.local/share/chezmoi/scripts/import.sh
#
# macOS 標準の bash 3.2 でも動くように書いている。
set -o pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v chezmoi >/dev/null 2>&1; then
  echo "chezmoi が見つかりません。brew install chezmoi のあと chezmoi init kuuumaaaa を実行してください" >&2
  exit 1
fi

# 取り込み候補(存在するものだけ add する)
targets=(
  # シェル
  "$HOME/.zshrc"
  "$HOME/.zprofile"
  "$HOME/.zshenv"
  # Git
  "$HOME/.gitconfig"
  "$HOME/.config/git/ignore"
  # GitHub CLI(エイリアスなど。トークン入りの hosts.yml は .chezmoiignore で除外)
  "$HOME/.config/gh/config.yml"
  # エディタ(vim しかないリモートで役立つ)
  "$HOME/.vimrc"
  # Claude Code
  "$HOME/.claude/settings.json"
  "$HOME/.claude/agents"
  "$HOME/.claude/commands"
  "$HOME/.claude/skills"
)

# 次のものは意図的に入れていない:
#   ~/.claude/CLAUDE.md、~/.gemini/GEMINI.md … 共通ルール(home/.chezmoitemplates/AGENTS.md)から生成する。
#                                           中身は手でテンプレートへ移す(初回 apply 前に .bak へ自動退避される)
#   ~/.gemini/settings.json              … modify_settings.json で context.fileName だけを書き換える
#   ~/.ssh/config                       … ホスト名やユーザー名が見える。リポジトリを非公開にしたら検討
#   ~/.claude-code-router/config.json   … API キーが入りやすい。キーを 1Password などに移してからテンプレート化

echo "== 既存の設定を取り込みます =="
added=()
skipped=()
failed=()
for t in "${targets[@]}"; do
  if [ ! -e "$t" ]; then
    skipped+=("$t")
    continue
  fi
  if chezmoi add "$t"; then
    added+=("$t")
  else
    failed+=("$t")
  fi
done

# Homebrew で入れているものを Brewfile に書き出す
if command -v brew >/dev/null 2>&1; then
  if brew bundle dump --file="$repo/Brewfile" --force --describe; then
    git -C "$repo" add Brewfile
    git -C "$repo" commit -q -m "Brewfile を現在の Mac の内容で更新" >/dev/null 2>&1 || true
    added+=("Brewfile")
  else
    failed+=("Brewfile")
  fi
fi

echo
echo "== 結果 =="
if [ ${#added[@]} -gt 0 ]; then
  echo "取り込んだもの:"
  printf '  %s\n' "${added[@]}"
fi
if [ ${#skipped[@]} -gt 0 ]; then
  echo "存在しないのでスキップ:"
  printf '  %s\n' "${skipped[@]}"
fi
if [ ${#failed[@]} -gt 0 ]; then
  echo "失敗(秘密情報を検出した可能性があります。中身を確認してください):"
  printf '  %s\n' "${failed[@]}"
fi

echo
echo "次にやること:"
echo "  1. 中身を確認する:  chezmoi git -- log --stat"
echo "  2. 問題なければ push: chezmoi git -- push"
echo "  (autoPush を有効にしている場合は、すでに push 済みです)"

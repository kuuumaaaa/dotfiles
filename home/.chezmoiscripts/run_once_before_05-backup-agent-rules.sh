#!/bin/bash
# AI エージェントのルールファイルを chezmoi が初めて上書きする前に、今の中身を退避する。
# chezmoi は管理していない既存ファイルを確認なしで上書きするため。
# 各マシンで一度だけ実行される。退避したファイルの中身は、必要なら
# home/.chezmoitemplates/AGENTS.md(共通)か home/dot_claude/CLAUDE.md.tmpl(Claude だけ)へ移す。
set -euo pipefail

stamp="$(date +%Y%m%d-%H%M%S)"
for f in \
  "$HOME/.claude/CLAUDE.md" \
  "$HOME/.gemini/AGENTS.md" \
  "$HOME/.gemini/GEMINI.md" \
  "$HOME/.config/opencode/AGENTS.md"; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then
    cp -p "$f" "$f.bak-$stamp"
    echo "[backup] $f を $f.bak-$stamp に退避しました"
  fi
done

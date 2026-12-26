# dotfiles リポジトリでの作業ルール

このリポジトリは chezmoi のソースディレクトリ(Mac では `~/.local/share/chezmoi`)。
持ち主はターミナルをあまり開かないので、dotfiles の操作は基本的にエージェントが代行する。

## 構成

- `.chezmoiroot` によって、chezmoi のソースは `home/`。リポジトリ直下(README.md、CLAUDE.md、install.sh、scripts/、Brewfile)はホームに配られない。
- `home/` は chezmoi の命名規則に従う。
  - `dot_` → 先頭の `.`
  - `private_` → 所有者だけが読める権限
  - `.tmpl` → テンプレート
  - `run_onchange_` → 内容が変わったときに実行されるスクリプト
- テンプレート用のデータは `home/.chezmoidata/*.yaml`。
- マシンごとの値は `~/.config/chezmoi/chezmoi.toml` の `[data]` にある(`name`、`email`、`isWork`、`autoPush`、`headless`、`codespaces`)。

## 必ず守ること

- **このリポジトリは公開。** API キー、トークン、パスワード、秘密鍵、OAuth ファイルは絶対にコミットしない。
- 秘密の値が必要な設定は、値をテンプレートで注入する(例: 1Password の `onepasswordRead`)。値そのものは書かない。
- `.chezmoiignore` の除外は外さない。
- `chezmoi add` が秘密情報の検出で失敗したら、`--secrets=ignore` などで回避しない。持ち主に報告して判断を仰ぐ。
- `autoPush` が無効のマシンでは、push の前に変更内容(`chezmoi git -- log --stat` や差分)を持ち主に見せる。
- Claude Code の設定はシンボリックリンクにしない(skills や hooks が正しく動かない既知の問題がある)。chezmoi は既定の file モードのまま使う。

## よくある作業

| やりたいこと | 手順 |
|---|---|
| 設定ファイルを管理に追加 | `chezmoi add <path>` → 中身に秘密がないか確認 |
| ツールが書き換えた設定を取り込む | `chezmoi status` と `chezmoi diff` で確認 → `chezmoi re-add` |
| 設定を編集してホームに反映 | `chezmoi edit --apply <path>`、またはソースを編集して `chezmoi apply` |
| 他のマシンの変更を反映 | `chezmoi update` |
| AI エージェント共通のルールを変える | `home/.chezmoitemplates/AGENTS.md` を編集 → `chezmoi apply`(Claude・Gemini・Antigravity・OpenCode に配られる) |
| 共通スキルを足す | `home/.chezmoitemplates/skills/<名前>/SKILL.md` を作り、`home/dot_claude/skills/<名前>/SKILL.md.tmpl` と `home/dot_agents/skills/<名前>/SKILL.md.tmpl` から `{{ template "skills/<名前>/SKILL.md" . }}` で読み込む |
| MCP サーバーを追加 | `home/.chezmoidata/mcp.yaml` に追記 → `chezmoi apply` |
| ランタイムを追加・変更 | `home/dot_config/mise/config.toml` を編集 → `chezmoi apply`(mise install が走る) |
| Mac のアプリを追加 | `Brewfile` に追記 → `brew bundle --file=~/.local/share/chezmoi/Brewfile` |
| push | `chezmoi git -- push` |

## 注意点

- `re-add` はテンプレート(`.tmpl`)には効かない。テンプレート化したファイルはソース側を直接編集する。
- `~/.claude.json` は状態や履歴と同居しているので丸ごと管理しない。MCP は `mcp.yaml` 経由で登録する。
- `~/.claude/CLAUDE.md`、`~/.gemini/AGENTS.md`、`~/.config/opencode/AGENTS.md`、共通スキルはテンプレートから生成している。ホーム側を直接直さず、`home/.chezmoitemplates/` を編集する。
- `~/.gemini/settings.json` は `modify_settings.json` で `context.fileName` だけを書き換えている。ほかの値は Gemini CLI が書いたまま。
- `mcp.yaml` から消したサーバーは自動では消えない。`claude mcp remove --scope user <name>` で消す。
- マシンによって中身を変えたいファイルは、`chezmoi chattr +template <path>` でテンプレートにしてから `{{ if .isWork }}` や `{{ if eq .chezmoi.os "darwin" }}` で出し分ける。

## 残タスク(持ち主と相談しながら進める)

- `.zshrc` に残っている Fig の行を削除する。
- nodebrew / pyenv から mise へ移行する(`.zshrc` の該当 PATH 設定を消し、`eval "$(mise activate zsh)"` を追加)。
- `.gitconfig` のメールアドレスを `isWork` で出し分ける。

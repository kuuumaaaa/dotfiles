# dotfiles

Mac(と必要ならリモート環境)の設定を [chezmoi](https://www.chezmoi.io/) で管理するリポジトリ。
ふだんの操作は Claude などのエージェントに任せる前提で、手順は [CLAUDE.md](CLAUDE.md) にまとめている。

## 役割分担

| 対象 | 管理方法 | 場所 |
|---|---|---|
| 設定ファイル(zsh, Git, Claude Code, Gemini CLI など) | chezmoi | `home/` |
| 言語ランタイム(Node, Python, Bun など) | mise | `home/dot_config/mise/config.toml` |
| Mac のアプリ・CLI | Homebrew | `Brewfile` |
| Claude Code の MCP サーバー | chezmoi のデータ + スクリプト | `home/.chezmoidata/mcp.yaml` |
| Claude Code のプラグイン(pstack など) | chezmoi のデータ + スクリプト | `home/.chezmoidata/claude-plugins.yaml` |

## 構成

```
.
├── .chezmoiroot          # chezmoi のソースは home/ だと指定
├── home/                 # ← ここがホームディレクトリに配られる
│   ├── .chezmoi.toml.tmpl    # init 時の質問とマシンごとの設定
│   ├── .chezmoiignore        # 管理しないもの(秘密情報など)
│   ├── .chezmoidata/         # テンプレートから使うデータ(MCP とプラグインの定義)
│   ├── .chezmoiscripts/      # apply 時に走るスクリプト(MCP 登録、mise install、プラグイン導入)
│   └── dot_config/mise/      # mise の設定
├── install.sh            # リモート環境・Codespaces 用
├── scripts/import.sh     # Mac の既存設定の初回取り込み
├── Brewfile
└── CLAUDE.md             # エージェント向けの作業ルール
```

`home/` の中は chezmoi の命名規則で、`dot_zshrc` は `~/.zshrc`、`private_` は他人に読めない権限、`.tmpl` はテンプレートを表す。

## はじめてのセットアップ(Mac)

```sh
# 1. chezmoi と mise を入れる
brew install chezmoi mise

# 2. このリポジトリを取得(名前・メール・会社マシンか・自動 push するかを聞かれる)
chezmoi init kuuumaaaa

# 3. 今ある設定を取り込む(ホーム側は変更しない)
~/.local/share/chezmoi/scripts/import.sh

# 4. 取り込んだ中身に秘密情報がないか確認してから push
chezmoi git -- log --stat
chezmoi git -- push

# 5. 差分を確認してから適用(mise の設定が置かれ、mise install が走る)
chezmoi diff
chezmoi apply
```

## ふだんの使い方

基本は Claude に頼めばよい(例:「この設定を dotfiles に入れて」「dotfiles を最新にして」)。自分でやる場合は次のとおり。

| やりたいこと | コマンド |
|---|---|
| 新しい設定ファイルを管理に入れる | `chezmoi add ~/.config/foo/config` |
| ツールが書き換えた設定を取り込む | `chezmoi re-add` |
| 何が変わっているか見る | `chezmoi status` / `chezmoi diff` |
| 他のマシンでの変更を反映する | `chezmoi update` |
| push する | `chezmoi git -- push` |

## リモート環境・Codespaces

- **Linux サーバーなど**: `sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply kuuumaaaa`
- **GitHub Codespaces**: GitHub の Settings → Codespaces → Dotfiles でこのリポジトリを指定すると、`install.sh` が自動で実行される。非対話なので質問はスキップされ、mise install も行わない。

## 管理しないもの

`.chezmoiignore` と `add.secrets = "error"`(秘密情報を検出したら add を止める)の二重で防いでいる。

- 認証情報: `~/.claude.json`、Claude / Gemini の認証ファイル、`gh` の `hosts.yml`、SSH 鍵、`~/.aws/credentials`、`~/.terraform.d`、`~/.serverless`、`~/credential`
- シェルの履歴
- リポジトリが公開なので、`~/.ssh/config` と `~/.claude-code-router/config.json` も入れていない

## 残タスク

- [ ] `.zshrc` に残っている Fig の行を削除する(Fig はサービス終了済み)
- [ ] nodebrew / pyenv から mise へ移行する(`.zshrc` の PATH 設定を消し、`eval "$(mise activate zsh)"` を追加)
- [ ] `.gitconfig` のメールアドレスを、会社マシンかどうか(`isWork`)で出し分ける
- [ ] `CLAUDE.md` / `GEMINI.md` の共通部分を `home/.chezmoitemplates/` にまとめる

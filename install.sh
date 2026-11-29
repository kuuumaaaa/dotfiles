#!/bin/sh
# リモート環境・GitHub Codespaces 用のセットアップ。
# Codespaces はこのリポジトリを dotfiles に指定すると、このファイルを自動で実行する。
# chezmoi が無ければ ~/.local/bin に入れ、このリポジトリをソースにして適用する。
set -e

if ! chezmoi="$(command -v chezmoi)"; then
  bin_dir="$HOME/.local/bin"
  chezmoi="$bin_dir/chezmoi"
  echo "chezmoi を $bin_dir にインストールします" >&2
  if command -v curl >/dev/null; then
    sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b "$bin_dir"
  elif command -v wget >/dev/null; then
    sh -c "$(wget -qO- https://get.chezmoi.io)" -- -b "$bin_dir"
  else
    echo "chezmoi のインストールには curl か wget が必要です" >&2
    exit 1
  fi
fi

# このスクリプトがあるディレクトリ(= リポジトリのルート)
script_dir="$(cd -P -- "$(dirname -- "$0")" && pwd -P)"

exec "$chezmoi" init --apply "--source=$script_dir"

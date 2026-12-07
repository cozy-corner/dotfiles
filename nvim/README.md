# Neovim

プラグインマネージャは [lazy.nvim](https://github.com/folke/lazy.nvim)。Leader キーは `Space`。

## プラグイン

| プラグイン | 用途 |
|---|---|
| [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | カラースキーム (Wave) |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | parser 管理 (main ブランチ。要 `tree-sitter-cli`) |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | ファジーファインダー |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP クライアント設定 |
| [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) | 補完エンジン (LSP + パス) |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | ファイルエクスプローラー |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | 変更行の表示・hunk 操作・blame |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | キーバインドヘルプ表示 |
| [flash.nvim](https://github.com/folke/flash.nvim) | 高速カーソル移動 |
| [nvim-surround](https://github.com/kylechui/nvim-surround) | 囲み文字の操作 |
| [nvim-autopairs](https://github.com/windwp/nvim-autopairs) | 閉じかっこ・引用符の自動挿入 |
| [Comment.nvim](https://github.com/numToStr/Comment.nvim) | コメントトグル |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Markdown リッチ表示 |
| [markdown-preview.nvim](https://github.com/iamcco/markdown-preview.nvim) | ブラウザプレビュー (Mermaid 対応) |
| [csvview.nvim](https://github.com/hat0uma/csvview.nvim) | CSV テーブル表示 |

## Kotlin の文字列内ハイライト

IntelliJ と同じ `// language=sql` `json` `yaml` `csv` のコメント（大文字小文字は区別しない。`postgresql` は sql 扱い）の直後の文字列を、その言語でハイライトする。クエリは `after/queries/kotlin/injections.scm`。

## LSP サーバー (Nix)

`lua_ls`, `ts_ls`, `harper_ls`, `pyright`, `rust_analyzer` — `nix/home.nix` の `home.packages` で入れる。常に有効化する。

## LSP サーバー (Nix 外)

`gleam` — LSP は gleam 本体に同梱。`gleam` コマンドがある環境でだけ有効化される (要 `gleam` `erlang` `rebar3`)

`fsautocomplete` — `fsautocomplete` コマンドがある環境でだけ有効化される (要 .NET SDK。nixpkgs 版は PATH 上の dotnet を優先して起動に失敗することがあるため Nix では入れない)

`kotlin_lsp` — JetBrains 公式。`kotlin-lsp` コマンドがある環境でだけ有効化される (要 `kotlin-lsp`)

## キーバインド

### 一般

| キー | 動作 |
|---|---|
| `jj` (Insert) | ESC |
| `kj` (Visual) | ESC |
| `[b` / `]b` | 前/次のバッファ |
| `%%` (コマンドライン) | 現在のファイルのディレクトリに展開 |
| `<Leader>yf` | `path:行番号` をクリップボードへ |
| `<Leader>cc` (Visual) | 選択行をファイル名・行番号付きコードブロックでクリップボードへ |

### Telescope (`<Leader>f` グループ)

| キー | 動作 |
|---|---|
| `<Leader>ff` | ファイル検索 |
| `<Leader>fg` | テキスト検索 (live grep) |
| `<Leader>fb` | バッファ一覧 |
| `<Leader>fh` | ヘルプタグ |
| `<Leader>fr` | 最近のファイル |
| `<Leader>/` | 現在のバッファ内検索 |

### Git (`<Leader>g` グループ)

| キー | 動作 |
|---|---|
| `<Leader>gc` | コミット履歴 |
| `<Leader>gs` | Git status |
| `<Leader>gb` | ブランチ一覧 |

### Git hunk (`<Leader>h` グループ / gitsigns)

| キー | 動作 |
|---|---|
| `]c` / `[c` | 次/前の hunk |
| `<Leader>hs` | hunk を stage（Visual では選択行） |
| `<Leader>hr` | hunk を元に戻す（Visual では選択行） |
| `<Leader>hp` | hunk をプレビュー |
| `<Leader>hb` | カーソル行の blame |
| `<Leader>hd` | 差分の基準を `origin/main` との merge-base に切替/復帰（PR の変更行だけ sign 表示） |

### LSP

| キー | 動作 |
|---|---|
| `gd` / `gD` | 定義 / 宣言にジャンプ |
| `gi` / `gr` | 実装 / 参照一覧 |
| `K` | ホバー情報 |
| `<Leader>rn` | リネーム |
| `<Leader>ca` | コードアクション |
| `<Leader>cf` | フォーマット |
| `[d` / `]d` | 前/次の診断 |

### ファイルエクスプローラー

| キー | 動作 |
|---|---|
| `<Leader>e` | NvimTree トグル |
| `<Leader>fe` | 現在のファイルを表示 |

### Flash

| キー | 動作 |
|---|---|
| `s` | Flash ジャンプ |
| `S` | Flash Treesitter |

### Markdown

| キー | 動作 |
|---|---|
| `<Leader>mp` | ブラウザプレビュー開始 |
| `<Leader>ms` | プレビュー停止 |

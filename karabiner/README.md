# Karabiner-Elements

`~/.config/karabiner` ごと symlink している（`karabiner.json` 単体の symlink は変更検知されない）。`automatic_backups/` は管理外。

## ルール

| キー | 動作 |
|---|---|
| `F18` / `F19` | Night Shift の色温度を -10 / +10（0〜100。要 `nightlight`） |
| `jj`（Ghostty・日本語入力中） | 変換中の `j` を消し、英数に切り替えて Escape（nvim の `jj` → ESC 相当） |

`F18` / `F19` は Cornix の右ダイヤルが送る（[`vial/cornix.vil`](../vial/cornix.vil) の `encoder_layout`）。

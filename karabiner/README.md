# Karabiner-Elements

`~/.config/karabiner` ごと symlink している（`karabiner.json` 単体の symlink は変更検知されない）。`automatic_backups/` は管理外。

## ルール

| キー | 動作 |
|---|---|
| `F18` / `F19` | Night Shift の色温度を -10 / +10（0〜100。要 `nightlight`） |
| `jj`（Ghostty・日本語入力中） | 変換中の `j` を消し、英数に切り替えて Escape（nvim の `jj` → ESC 相当） |

`F18` / `F19` は Cornix の右ダイヤルが送る（[`vial/cornix.vil`](../vial/cornix.vil) の `encoder_layout`）。

## Caps / Control の入れ替え

内蔵キーボード（vendor 1452 / product 834。Mac16,5 は vendor / product ID が 0 で、`identifiers` が `is_keyboard` だけになる）は Karabiner の `simple_modifications` で `caps_lock` ↔ `left_control` を入れ替える。macOS のシステム設定（修飾キー）では入れ替えない。`ignore: true` にすると `jj` ルールが効かないため、`ignore: false` のまま Karabiner 側で入れ替える。

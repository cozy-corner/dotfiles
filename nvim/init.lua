-- 基本設定
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 10
vim.opt.clipboard:append("unnamedplus")
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.timeoutlen = 300
vim.opt.undofile = true -- 閉じても undo 履歴を残す（undodir は既定の ~/.local/state/nvim/undo）

-- リーダーキーをスペースに設定
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ESC
vim.keymap.set("i", "jj", "<Esc>", { noremap = true, silent = true })
vim.keymap.set("v", "kj", "<Esc>", { noremap = true, silent = true })

-- 数値インクリメント/デクリメントを無効化（カーソル下の数字を気づかず書き換える誤爆防止）
vim.keymap.set("n", "<C-a>", "<Nop>", { noremap = true, silent = true })
vim.keymap.set("n", "<C-x>", "<Nop>", { noremap = true, silent = true })

-- バッファ移動のキーマッピング
vim.keymap.set("n", "[b", ":bprevious<CR>", { noremap = true, silent = true, desc = "Previous buffer" })
vim.keymap.set("n", "]b", ":bnext<CR>", { noremap = true, silent = true, desc = "Next buffer" })
vim.keymap.set("n", "[B", ":bfirst<CR>", { noremap = true, silent = true, desc = "First buffer" })
vim.keymap.set("n", "]B", ":blast<CR>", { noremap = true, silent = true, desc = "Last buffer" })

-- コマンドラインで%%を現在のファイルのディレクトリに展開
vim.keymap.set("c", "%%", function()
  if vim.fn.getcmdtype() == ":" then
    return vim.fn.expand("%:h") .. "/"
  else
    return "%%"
  end
end, { expr = true })

-- パスは cwd 基準の相対パス
vim.keymap.set("n", "<leader>yf", function()
  local loc = vim.fn.expand("%:.") .. ":" .. vim.fn.line(".")
  vim.fn.setreg("+", loc)
  vim.notify("Yanked: " .. loc)
end, { desc = "Yank path:line" })

vim.keymap.set("x", "<leader>cc", function()
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then s, e = e, s end
  local lines = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
  local header = string.format('```%s filename="%s" line=%d', vim.bo.filetype, vim.fn.expand("%:."), s)
  vim.fn.setreg("+", table.concat({ header, table.concat(lines, "\n"), "```" }, "\n"))
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  vim.notify(string.format("Copied %d lines as codeblock", e - s + 1))
end, { desc = "Copy as codeblock" })

-- curl で GET して JSON を返す。失敗時は nil
-- 同期で待つ: 待機中に打ったキーは先行入力として置換後に処理されるので取りこぼさない
local function fetch_json(url, params)
  local cmd = { "curl", "-s", "--max-time", "3", "--get", url }
  for k, v in pairs(params) do
    vim.list_extend(cmd, { "--data-urlencode", k .. "=" .. v })
  end
  local res = vim.system(cmd, { text = true }):wait()
  local ok, data = pcall(vim.json.decode, res.stdout)
  if res.code == 0 and ok and type(data) == "table" then
    return data
  end
end

-- 入力モードのまま、カーソル直前の日本語（またはローマ字）を英訳して置き換える
vim.keymap.set("i", "<C-t>", function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local before = vim.api.nvim_get_current_line():sub(1, col)
  -- 直前に続く非 ASCII バイト列を日本語の1語とみなす（「I got ザリガニ」→「ザリガニ」）。
  -- なければ直前の英字列をローマ字とみなす（「I got zarigani」→「zarigani」）
  local word = before:match("[\128-\255]+$") or before:match("%a+$")
  if not word then
    return
  end
  local ja = word
  if word:match("^%a") then
    -- 翻訳 API はローマ字を訳さないので、先に Google 入力ツールで日本語に変換する
    local conv = fetch_json("https://inputtools.google.com/request", { text = word, itc = "ja-t-i0-und", num = "1" })
    ja = vim.tbl_get(conv or {}, 2, 1, 2, 1)
  end
  local data
  -- 非公式 API なので client ごとにレート制限される。弾かれたら次の client を試す
  for _, client in ipairs({ "dict-chrome-ex", "gtx" }) do
    data = ja and fetch_json("https://translate.googleapis.com/translate_a/single?sl=ja&tl=en&dt=t", { client = client, q = ja })
    if data and type(data[1]) == "table" then
      break
    end
  end
  if not data or type(data[1]) ~= "table" then
    vim.notify("翻訳に失敗しました", vim.log.levels.WARN)
    return
  end
  local text = table.concat(vim.tbl_map(function(seg) return seg[1] end, data[1]))
  local start = col - #word
  -- Google は単語単体の訳を文頭扱いで大文字始まりにするので、文中なら小文字に戻す。
  -- 2文字目も大文字なら略語（API など）とみなして触らない
  if before:sub(1, start):match("[^%s.!?]%s*$") then
    text = text:gsub("^(%u)(%l)", function(a, b) return a:lower() .. b end)
  end
  vim.api.nvim_buf_set_text(0, row - 1, start, row - 1, col, { text })
  vim.api.nvim_win_set_cursor(0, { row, start + #text })
end, { desc = "直前の日本語（ローマ字可）を英訳して置換" })

-- lazy.nvimのセットアップ
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.mkdir(vim.fn.stdpath("data") .. "/lazy", "p")
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- LSP サーバー一覧。optional は必要なツールチェーンがある環境でだけ有効化する
local lsp_servers = (function()
  local servers = {
    "lua_ls",
    "ts_ls",
    "harper_ls",
  }
  local optional = {
    fsautocomplete = "dotnet", -- F# LSP は .NET SDK 必須
    rust_analyzer = "cargo",   -- Rust ツールチェーンが必要
    pyright = "python3",       -- Python が必要
  }
  for server, exe in pairs(optional) do
    if vim.fn.executable(exe) == 1 then
      table.insert(servers, server)
    end
  end
  return servers
end)()

-- プラグイン設定
require("lazy").setup({
  -- Kanagawa (Ghostty / tmux と統一)
  {
    "rebelot/kanagawa.nvim",
    name = "kanagawa",
    priority = 1000,
    config = function()
      require("kanagawa").setup({
        theme = "wave", -- wave, dragon, lotus
        transparent = false,
      })
      vim.cmd.colorscheme("kanagawa-wave")
    end,
  },

  -- Treesitter: parser とクエリの管理（ハイライト開始は末尾の FileType autocmd）
  -- main ブランチには auto_install がなく、ファイルを開いても parser は入らない。
  -- ここに書いた言語だけが Treesitter でハイライトされる（Markdown のコードブロック内も同じ）
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "bash",
        "css",
        "csv",
        "diff",
        "fsharp",
        "gleam",
        "go",
        "html",
        "javascript",
        "json",
        "kotlin",
        "python",
        "rust",
        "sql",
        "toml",
        "tsx",
        "typescript",
        "yaml",
      })
    end,
  },

  -- render-markdown.nvim: Markdownのリッチ表示
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      -- Insert modeでレンダリングを無効化
      modes = { "n", "c", "v" }, -- normal, command, visual modeのみ
      -- カーソル行も通常表示
      anti_conceal = {
        enabled = true,
      },
      -- 余白を無効化（ペインいっぱいに表示）
      padding = {
        highlight = nil,
      },
      win_options = {
        conceallevel = {
          default = 2,
          rendered = 2,
        },
        concealcursor = {
          default = "",
          rendered = "",
        },
      },
    },
    ft = { "markdown" },
  },

  -- markdown-preview.nvim: ブラウザでMarkdown/Mermaidプレビュー
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = "cd app && npm install",
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      vim.g.mkdp_auto_close = 0 -- プレビューを閉じてもブラウザを閉じない
      vim.g.mkdp_theme = "dark" -- dark テーマ
      vim.g.mkdp_markdown_css = vim.fn.stdpath("config") .. "/markdown.css"

      -- キーマッピング
      vim.keymap.set("n", "<leader>mp", ":MarkdownPreview<CR>", { noremap = true, silent = true, desc = "Markdown preview" })
      vim.keymap.set("n", "<leader>ms", ":MarkdownPreviewStop<CR>", { noremap = true, silent = true, desc = "Stop markdown preview" })
    end,
    ft = { "markdown" },
  },

  -- obsidian.nvim: Obsidian vault連携
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    opts = {
      legacy_commands = false,
      workspaces = {
        { path = vim.env.OBSIDIAN_VAULT },
      },
      picker = {
        name = "telescope.nvim",
      },
      -- render-markdown.nvimが描画を担当するため無効化（二重描画回避）
      ui = {
        enable = false,
      },
      -- 既存ノートへのtype後付けを可能にしつつ、id/aliases/tagsの自動付与は抑止（gitノイズ回避）
      frontmatter = {
        enabled = true,
        func = function(note)
          return note.metadata or {}
        end,
      },
      new_notes_location = "notes_subdir",
      notes_subdir = nil,
      -- ファイル名をタイトルそのままに（既存の命名規則に合わせる）
      note_id_func = function(title)
        if title ~= nil and title ~= "" then
          return title
        end
        return tostring(os.time())
      end,
      daily_notes = {
        folder = nil,
        date_format = "YYYY-MM-DD",
        template = "diary.md",
        default_tags = {},
      },
      templates = {
        folder = "templates",
      },
      completion = {
        min_chars = 2,
      },
    },
  },

  -- Telescope: ファジーファインダー
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  -- gitsigns: 変更行の表示と hunk 操作
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function map(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
        end
        -- diff モード中は標準の ]c / [c（差分間の移動）を優先する
        map("n", "]c", function()
          if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
        end, "Next hunk")
        map("n", "[c", function()
          if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
        end, "Previous hunk")
        map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
        map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage lines")
        map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset lines")
        map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
        map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
        -- PR レビュー用: 差分の基準を main との merge-base に切り替え、sign を PR の変更行だけにする
        map("n", "<leader>hd", function()
          if vim.g.gitsigns_pr_base then
            vim.g.gitsigns_pr_base = false
            gs.change_base(nil, true)
            return
          end
          local base = vim.trim(vim.fn.system({ "git", "merge-base", "origin/main", "HEAD" }))
          if vim.v.shell_error ~= 0 then
            vim.notify("merge-base origin/main HEAD に失敗", vim.log.levels.ERROR)
            return
          end
          vim.g.gitsigns_pr_base = true
          gs.change_base(base, true)
        end, "Toggle diff base: PR (merge-base origin/main)")
      end,
    },
  },

  -- Which-key: キーバインディングのヘルプ表示
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
    config = function()
      require("which-key").setup()
    end,
  },

  -- nvim-surround: 囲み文字の操作
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup()
    end,
  },

  -- nvim-autopairs: 閉じかっこ・引用符の自動挿入
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {},
  },

  -- Comment.nvim: コメントアウトの操作
  {
    "numToStr/Comment.nvim",
    opts = {},
    config = function()
      require("Comment").setup()
    end,
  },

  -- flash.nvim: 高速な移動とテキスト選択
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- nvim-tree: ファイルエクスプローラー
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      -- disable netrw at the very start of your init.lua
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1

      -- enable 24-bit colour
      vim.opt.termguicolors = true

      require("nvim-tree").setup({
        sort = {
          sorter = "case_sensitive",
        },
        view = {
          width = 30,
        },
        renderer = {
          group_empty = true,
        },
        filters = {
          dotfiles = false,
        },
      })

      -- キーマッピング
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true, desc = "Toggle file explorer" })
      vim.keymap.set("n", "<leader>fe", ":NvimTreeFindFile<CR>", { noremap = true, silent = true, desc = "Find current file in explorer" })
    end,
  },

  -- Mason: LSPサーバー管理
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = lsp_servers,
        automatic_enable = false,
      })
    end,
  },

  -- LSP設定
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- 全サーバー共通の設定（capabilitiesをワイルドカードでマージ）
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- lua_ls用の特別な設定
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = {
              version = "LuaJIT",
            },
            diagnostics = {
              globals = { "vim" },
            },
            workspace = {
              checkThirdParty = false,
            },
            telemetry = {
              enable = false,
            },
          },
        },
      })

      -- 英文チェックは Markdown だけ（既定ではコード中のコメントも対象になる）
      vim.lsp.config("harper_ls", {
        filetypes = { "markdown" },
        settings = {
          ["harper-ls"] = {
            linters = {
              SentenceCapitalization = false,
              UseTitleCase = false,
              ToDoHyphen = false,
            },
          },
        },
      })

      -- LSPサーバーを有効化
      vim.lsp.enable(lsp_servers)

      -- gleam の LSP は gleam 本体に同梱で Mason 管理外なので lsp_servers（ensure_installed に渡る）とは別に有効化
      if vim.fn.executable("gleam") == 1 then
        vim.lsp.enable("gleam")
      end

      if vim.fn.executable("kotlin-lsp") == 1 then
        -- lspconfig 既定の cmd は intellij-server で brew 版の実行名と合わない
        vim.lsp.config("kotlin_lsp", { cmd = { "kotlin-lsp", "--stdio" } })
        vim.lsp.enable("kotlin_lsp")
      end

      -- LSP attach時のキーマッピング設定
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf, noremap = true, silent = true }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
          vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
          vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          -- vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = ev.buf, noremap = true, silent = true, desc = "Rename symbol" })
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, noremap = true, silent = true, desc = "Code action" })
          vim.keymap.set("n", "<leader>cf", function()
            vim.lsp.buf.format { async = true }
          end, { buffer = ev.buf, noremap = true, silent = true, desc = "Format code" })
          vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
          vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
          vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { buffer = ev.buf, noremap = true, silent = true, desc = "Show diagnostics" })
          vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { buffer = ev.buf, noremap = true, silent = true, desc = "Diagnostic list" })
        end,
      })
    end,
  },

  -- 補完エンジン
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-path",
    },
  },

  -- csvview.nvim: CSVファイルのテーブル表示
  {
    "hat0uma/csvview.nvim",
    ft = { "csv", "tsv" },
    config = function()
      require("csvview").setup({
        view = {
          display_mode = "border", -- "border"または"highlight"
        },
        keymaps = {
          -- テキストオブジェクト（CSVファイルでのみ有効）
          textobject_field_inner = { "if", mode = { "o", "x" } },
          textobject_field_outer = { "af", mode = { "o", "x" } },
        },
      })

      -- CSVファイルを開いたときに自動で有効化
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "csv", "tsv" },
        callback = function()
          vim.cmd("CsvViewEnable")
        end,
      })
    end,
  },

})

-- Telescopeキーマッピング
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fr', builtin.oldfiles, { desc = 'Recent files' })
vim.keymap.set('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = 'Search in current buffer' })
vim.keymap.set('n', '<leader>gc', builtin.git_commits, { desc = 'Git commits' })
vim.keymap.set('n', '<leader>gs', builtin.git_status, { desc = 'Git status' })
vim.keymap.set('n', '<leader>gb', builtin.git_branches, { desc = 'Git branches' })

vim.api.nvim_create_user_command("Vb", function()
  vim.cmd([[!git -C "$OBSIDIAN_VAULT" add -A && git -C "$OBSIDIAN_VAULT" commit -m "vault backup: $(date '+\%Y-\%m-\%d \%H:\%M:\%S')" && git -C "$OBSIDIAN_VAULT" pull --no-edit && git -C "$OBSIDIAN_VAULT" push]])
end, { desc = "Vault backup (git add+commit+pull+push)" })

-- Obsidian操作（すべて <leader>o 配下）
-- ナビゲーション
vim.keymap.set('n', '<leader>ob', '<cmd>Obsidian backlinks<cr>', { desc = 'backlinks' })
vim.keymap.set('n', '<leader>od', '<cmd>Obsidian today<cr>',     { desc = 'today (daily)' })

-- 種別テンプレを現在のノートに適用（箱→後から種別付け）
vim.keymap.set('n', '<leader>otf', '<cmd>Obsidian template fleeting<cr>',   { desc = 'type: fleeting' })
vim.keymap.set('n', '<leader>otp', '<cmd>Obsidian template permanent<cr>',  { desc = 'type: permanent' })
vim.keymap.set('n', '<leader>otl', '<cmd>Obsidian template literature<cr>', { desc = 'type: literature' })
vim.keymap.set('n', '<leader>ots', '<cmd>Obsidian template structure<cr>',  { desc = 'type: structure' })
vim.keymap.set('n', '<leader>otd', '<cmd>Obsidian template diary<cr>',      { desc = 'type: diary' })

-- テンプレから新規ノートを作成（タイトルを聞いてから作る）
local function new_from_template(template)
  vim.ui.input({ prompt = 'Title: ' }, function(title)
    if title and title ~= '' then
      vim.cmd('Obsidian new_from_template ' .. title .. ' ' .. template)
    end
  end)
end
vim.keymap.set('n', '<leader>onf', function() new_from_template('fleeting') end,   { desc = 'new: fleeting' })
vim.keymap.set('n', '<leader>onp', function() new_from_template('permanent') end,  { desc = 'new: permanent' })
vim.keymap.set('n', '<leader>onl', function() new_from_template('literature') end, { desc = 'new: literature' })
vim.keymap.set('n', '<leader>ons', function() new_from_template('structure') end,  { desc = 'new: structure' })

-- Which-keyグループ登録
local wk = require("which-key")
wk.add({
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>h", group = "Git hunk" },
  { "<leader>o", group = "Obsidian" },
  { "<leader>ot", group = "apply template" },
  { "<leader>on", group = "new note" },
})

-- 補完の設定
local cmp = require("cmp")

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    -- <C-Space>はmacOSの入力ソース切替に奪われるため<C-l>
    ["<C-l>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
  }, {
    { name = "path" },
  }),
})

-- 診断表示の設定
vim.diagnostic.config({
  update_in_insert = false,
})

-- Markdownリンク追従。標準の gf/<CR> は見出しアンカーや [ラベル] 上を追えないため補う。
--   [x](#見出し)          -> 同一バッファ内の見出しへ
--   [x](./file.md)        -> 現在ファイル基準の相対パスで開く
--   [x](./file.md#見出し) -> ファイルを開いてその見出しへ
--   [x](https://…)        -> vim.ui.open で開く
-- リンク外では引数の標準動作（gf / +）にフォールバックし、<C-o> で辿る前に戻れる。
local function md_slug(s)
  s = s:gsub("%*%*", ""):lower()
  s = s:gsub("%s+", "-")
  -- ASCII語句・ハイフン・多バイト(UTF-8)以外を除去。%wはASCIIのみなので日本語は\128-\255で残す
  s = s:gsub("[^%w%-\128-\255]", "")
  return s
end

local function md_jump_to_heading(anchor)
  local slug = md_slug(anchor)
  for i, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local h = l:match("^#+%s+(.*)$")
    if h and md_slug(h) == slug then
      vim.api.nvim_win_set_cursor(0, { i, 0 })
      vim.cmd("normal! zz")
      return true
    end
  end
  return false
end

local function md_link_target()
  local line, col = vim.api.nvim_get_current_line(), vim.fn.col('.')
  local init = 1
  while true do
    -- %b() でバランス括弧を取り、URL内の括弧 (…/Foo_(bar)) で途中切れしないようにする
    local s, e, paren = line:find("%[.-%](%b())", init)
    if not s then return nil end
    if col >= s and col <= e then return paren:sub(2, -2) end
    init = e + 1
  end
end

local function md_follow(fallback)
  local target = md_link_target()
  if not target then
    pcall(function() vim.cmd("normal! " .. fallback) end)
    return
  end
  vim.cmd("normal! m'") -- ジャンプリストに積み <C-o> で戻れるようにする
  if target:match("^%w[%w+.-]*://") then
    vim.ui.open(target)
    return
  end
  local path, anchor = target:match("^(.-)#(.+)$")
  path = path or target
  if path ~= "" then
    -- 絶対パス(/…) と ~ はそのまま(:pが~を展開)、相対パスのみ現在ファイル基準で解決
    local base = (path:sub(1, 1) == "/" or path:sub(1, 1) == "~") and path
      or vim.fn.expand('%:p:h') .. '/' .. path
    vim.cmd('edit ' .. vim.fn.fnameescape(vim.fn.fnamemodify(base, ':p')))
  end
  if anchor and not md_jump_to_heading(anchor) then
    vim.notify("見出しが見つかりません: #" .. anchor, vim.log.levels.WARN)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(args)
    -- リンク外では第2要素の標準動作（gf=ファイル追従 / +=次行）にフォールバック
    for _, m in ipairs({ { 'gf', 'gf' }, { '<cr>', '+' } }) do
      vim.keymap.set('n', m[1], function() md_follow(m[2]) end,
        { buffer = args.buf, silent = true, desc = 'Follow markdown link (or ' .. m[1] .. ')' })
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function(args)
    vim.keymap.set('n', '<cr>', '<cr><cmd>cclose<cr>',
      { buffer = args.buf, silent = true, desc = 'Jump and close quickfix' })
  end,
})

-- パーサーが利用可能な言語で Treesitter ハイライトを開始
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(args.buf, lang)
    end
  end,
})

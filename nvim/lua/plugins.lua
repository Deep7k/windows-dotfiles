local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
    gh("echasnovski/mini.nvim"),
    gh("neovim/nvim-lspconfig"),
    gh("mason-org/mason.nvim"),
    gh("lewis6991/gitsigns.nvim"),
    gh("folke/which-key.nvim"),
})

-- mini.nvim: files, picker, statusline, pairs
require("mini.files").setup()
require("mini.pick").setup()
require("mini.statusline").setup()
require("mini.pairs").setup()

local map = vim.keymap.set
map("n", "<leader>e", function()
    require("mini.files").open(vim.api.nvim_buf_get_name(0))
end, { desc = "File explorer" })
map("n", "<leader>ff", "<cmd>Pick files<cr>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Pick grep_live<cr>", { desc = "Live grep" })
map("n", "<leader>fb", "<cmd>Pick buffers<cr>", { desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Pick help<cr>", { desc = "Help tags" })

-- git
require("gitsigns").setup({
    on_attach = function(buf)
        local gs = require("gitsigns")
        local o = function(d) return { buffer = buf, desc = d } end
        map("n", "]h", function() gs.nav_hunk("next") end, o("Next hunk"))
        map("n", "[h", function() gs.nav_hunk("prev") end, o("Prev hunk"))
        map("n", "<leader>hp", gs.preview_hunk, o("Preview hunk"))
        map("n", "<leader>hr", gs.reset_hunk, o("Reset hunk"))
        map("n", "<leader>hb", gs.blame_line, o("Blame line"))
    end,
})

require("which-key").setup()

-- LSP: bash + powershell
-- Install servers with :MasonInstall bash-language-server powershell-editor-services
require("mason").setup()

local pses = vim.fn.stdpath("data") .. "/mason/packages/powershell-editor-services"
vim.lsp.config("powershell_es", { bundle_path = pses })
vim.lsp.enable({ "bashls", "powershell_es" })

vim.diagnostic.config({ virtual_text = true, severity_sort = true })

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, { autotrigger = true })
    end,
})

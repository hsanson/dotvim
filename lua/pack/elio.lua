local dev = require('pack.util')
dev.load_dev('~/Projects/vim/elio.nvim')


require('elio').setup({
  open_for_directories = true
})

vim.keymap.set({ "n", "v" }, "-", "<cmd>Elio<cr>", { desc = "Open elio at the current file" })

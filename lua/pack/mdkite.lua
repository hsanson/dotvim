vim.pack.add({ 'https://github.com/selimacerbas/kitehost.nvim' }, { load = true })
vim.pack.add({ 'https://github.com/selimacerbas/mdkite.nvim' }, { load = true })

require("mdkite").setup({
  browser = "falkon",
})

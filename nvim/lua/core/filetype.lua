vim.filetype.add({
  extension = {
    mdx = 'markdown',
  },
})

vim.filetype.add({
  filename = {
    [vim.fn.expand('~/dotfiles/git/config')] = 'gitconfig',
  },
})

return {
  'rbong/vim-flog',
  {
    'stevearc/dressing.nvim',
    config = function(_, opts) require('dressing').setup(opts) end,
  },
  'RRethy/vim-illuminate',
  'taybart/b64.nvim',

  -- VimScript
  'honza/vim-snippets', -- snippet pack
  -- 'tpope/vim-fugitive',
  'tpope/vim-eunuch',
  'AndrewRadev/linediff.vim',
  'will133/vim-dirdiff',
}

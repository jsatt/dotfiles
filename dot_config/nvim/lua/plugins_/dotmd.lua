return {
  'y3owk1n/dotmd.nvim',
  version = '*',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  opts = {
    root_dir = '~/notes',
    picker = 'telescope',
    default_split = 'vertical',
    rollover_todo = {
      enabled = true,
    },
  },
}

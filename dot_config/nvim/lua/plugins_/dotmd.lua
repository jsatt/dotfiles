return {
  'y3owk1n/dotmd.nvim',
  version = '*',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  opts = {
    root_dir = '~/notes',
    picker = 'telescope',
    default_split = 'none',
    rollover_todo = {
      enabled = true, -- carry unchecked todos under "## Tasks" forward to today's file
    },
  },
}

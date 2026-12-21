return {
  "yousefhadder/markdown-plus.nvim",
  ft = "markdown",
  config = function()
    require("markdown-plus").setup({
      list = {
        checkbox_states = { ' ', '/', '-' ,'x'},
      }
      -- Your custom configuration here
    })
  end,
}

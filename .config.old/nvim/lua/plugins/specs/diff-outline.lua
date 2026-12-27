return {
  name = "diff-outline",
  dir = vim.api.nvim_get_runtime_file("lua/plugins/diff-outline", false)[1],
  dependencies = { require("plugins.specs.mini-hipatterns") },
  config = function()
    require("diff-outline").setup({
      highlighters = {
        hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
      },
    })
  end,
}

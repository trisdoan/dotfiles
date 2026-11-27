return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          -- stdin linting ignores config files outside the project, so pass the global one explicitly
          args = { "--config", vim.fn.expand("~/.config/markdownlint/global.jsonc"), "-" },
        },
      },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      -- the default "hide" conceals the fence lines, which also hides the mermaid image drawn below the closing fence
      code = { border = "thin" },
    },
  },
}

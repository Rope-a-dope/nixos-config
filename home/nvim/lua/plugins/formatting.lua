return {
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      -- Use the project's own formatter configuration.
      opts.formatters_by_ft.elixir = { "mix" }
      opts.formatters_by_ft.heex = { "mix" }

      return opts
    end,
  },
}

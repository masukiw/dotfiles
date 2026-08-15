return {
  -- 自定义状态栏 lualine
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      -- 设置显示完整文件路径 (2 代表全路径)
      opts.sections.lualine_c[4] = {
        LazyVim.lualine.pretty_path({
          relative = "full", -- 使用全路径显示
        }),
      }
    end,
  },
}

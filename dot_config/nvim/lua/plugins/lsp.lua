return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          enabled = false,
        },
        clice = {
          cmd = { vim.fn.expand("~/.local/bin/clice"), "serve" },
          filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
          mason = false,
          root_markers = {
            "clice.toml",
            ".clice/clice.toml",
            ".clice/clice.local.toml",
            "compile_commands.json",
            ".git",
          },
          keys = {
            { "<localleader><localleader>", "<cmd>LspCliceSwitchSourceHeader<CR>", desc = "Switch Source/Header (C/C++)" },
            { "<leader>ch", "<cmd>LspCliceSwitchSourceHeader<CR>", desc = "Switch Source/Header (C/C++)" },
          },
        },
        marksman = {
          -- A code repository can contain thousands of unrelated Markdown files.
          -- Use single-file mode unless a Markdown workspace is explicitly marked.
          root_markers = { ".marksman.toml" },
          workspace_required = false,
        },
      },
    },
  },
}

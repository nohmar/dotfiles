return {
  "nvim-treesitter/nvim-treesitter",

  dependencies = {
    "RRethy/nvim-treesitter-endwise"
  },

  build = ":TSUpdate",

  branch = "main",

  lazy = false,

  config = function()
    local treesitter = require("nvim-treesitter")

    treesitter.install({
      "bash",
      "c",
      "diff",
      "elixir",
      "git_rebase",
      "graphql",
      "javascript",
      "json",
      "markdown",
      "rust",
      "ruby",
      "sql",
      "tsx",
      "typescript",
      "vimdoc",
      "yaml",
    })

    local group = vim.api.nvim_create_augroup("TreesitterAttach", {})

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end

        local function attach()
          if not vim.api.nvim_buf_is_valid(args.buf) then
            return
          end
          vim.treesitter.start(args.buf, lang)
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end

        if vim.tbl_contains(treesitter.get_installed(), lang) then
          attach()
        elseif vim.tbl_contains(treesitter.get_available(), lang) then
          treesitter.install(lang):await(function(err)
            if not err then
              vim.schedule(attach)
            end
          end)
        end
      end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = "ruby",
      callback = function()
        vim.opt_local.indentkeys:remove(".")
      end,
    })
  end
}

{ config, pkgs, ... }:
{
  programs.neovim = {
    plugins = with pkgs.vimPlugins; [
      copilot-vim
      tokyonight-nvim
      nvim-treesitter.withAllGrammars
      telescope-nvim
      nvim-tree-lua
      lualine-nvim
      nvim-web-devicons
    ];

    initLua = ''
      -- ==========================================================
      -- Tema y UI (Tokyonight, Telescope, Nvim-Tree, Lualine)
      -- ==========================================================
      local map = vim.keymap.set

      -- Tema
      require("tokyonight").setup({ style = "night", transparent = false })
      vim.cmd("colorscheme tokyonight")

      -- Telescope
      local ok, telescope = pcall(require, "telescope.builtin")
      if ok then
        map("n", "<leader>ff", telescope.find_files)
        map("n", "<leader>fg", telescope.live_grep)
        map("n", "<leader>fb", telescope.buffers)
      end

      -- Nvim-Tree
      local ok2, _ = pcall(require, "nvim-tree")
      if ok2 then
        local api = require("nvim-tree.api")

        local function toggle_tree_with_focus()
          if api.tree.is_visible() then
            api.tree.close()
            vim.cmd("wincmd p")
            if _G.is_editable_buffer and _G.is_editable_buffer(0) then
              vim.cmd("startinsert")
            end
          else
            vim.cmd("stopinsert")
            api.tree.open()
            api.tree.focus()
          end
        end

        require("nvim-tree").setup({
          view = {
            side = "right",
            width = 35,
          },
          actions = {
            open_file = {
              quit_on_open = false,
            },
          },
          on_attach = function(bufnr)
            api.config.mappings.default_on_attach(bufnr)

            vim.keymap.set("n", "<C-CR>", api.node.open.tab, {
              buffer = bufnr,
              silent = true,
              desc = "Abrir en nueva pestaña",
            })

            vim.api.nvim_create_autocmd("BufEnter", {
              buffer = bufnr,
              callback = function()
                vim.cmd("stopinsert")
              end,
            })
          end,
        })
        map({ "n", "i" }, "<C-b>", toggle_tree_with_focus)
      end

      -- Lualine
      local ok3, lualine = pcall(require, "lualine")
      if ok3 then
        lualine.setup({ options = { theme = "tokyonight" } })
      end
    '';
  };
}

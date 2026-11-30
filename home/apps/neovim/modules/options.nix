{ config, pkgs, ... }:
{
  programs.neovim.initLua = ''
    -- leader key
    vim.g.mapleader = " "

    -- opciones básicas
    vim.opt.number = true
    vim.opt.relativenumber = false
    vim.opt.numberwidth = 2
    vim.opt.tabstop = 2
    vim.opt.shiftwidth = 2
    vim.opt.expandtab = true
    vim.opt.termguicolors = true
    vim.opt.cursorline = false
    vim.opt.signcolumn = "yes"
    vim.opt.guicursor = "n-v-c:ver25,i-ci-ve:ver25,r-cr:hor20,o:hor50"
    vim.opt.scrolloff = 0
    vim.opt.sidescrolloff = 0

    -- autocmd para forzar 2 espacios en cualquier filetype
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "*",
      callback = function()
        vim.bo.tabstop = 2
        vim.bo.shiftwidth = 2
        vim.bo.softtabstop = 2
        vim.bo.expandtab = true
      end,
    })

    -- diagnóstico visual
    vim.diagnostic.config({
      virtual_text = {
        spacing = 2,
        prefix = "●",
      },
      signs = true,
      underline = true,
      update_in_insert = true,
      severity_sort = true,
      float = {
        border = "rounded",
        source = "if_many",
      },
    })

    local diagnostic_signs = {
      Error = "",
      Warn = "",
      Hint = "󰌵",
      Info = "",
    }

    for type, icon in pairs(diagnostic_signs) do
      local hl = "DiagnosticSign" .. type
      vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
    end

    -- función auxiliar global para saber si un buffer es editable
    function _G.is_editable_buffer(bufnr)
      bufnr = bufnr or 0
      return vim.bo[bufnr].buftype == "" and vim.bo[bufnr].modifiable
    end
  '';
}

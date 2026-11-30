{ config, pkgs, ... }:
{
  programs.neovim.initLua = ''
    -- ==========================================================
    -- Portapapeles del sistema
    -- ==========================================================
    local map = vim.keymap.set

    vim.api.nvim_create_autocmd("TextYankPost", {
      callback = function()
        local ev = vim.v.event
        if ev.operator == "y" and ev.regname == "" then
          vim.fn.setreg("+", ev.regcontents, ev.regtype)
        end
      end,
    })

    for _, key in ipairs({ "d", "x", "<BS>", "<Del>" }) do
      map("v", key, '"_d', { desc = "Borrar sin copiar" })
    end

    map("v", "<C-c>", '"+y', { desc = "Copiar" })
    map("v", "<C-x>", '"+d', { desc = "Cortar" })

    map("v", "<C-v>", '"+P', { desc = "Pegar sobre la selección" })
    map("n", "<C-v>", '"+p', { desc = "Pegar" })
    map("i", "<C-v>", "<C-r><C-o>+", { desc = "Pegar" })
  '';
}

{ config, pkgs, ... }:
{
  programs.neovim.initLua = ''
    -- ==========================================================
    -- Comportamiento "tipo VSCode" & Navegación general
    -- ==========================================================
    local map = vim.keymap.set

    local function visual_move(motion)
      local keys = vim.api.nvim_replace_termcodes(motion, true, false, true)
      return function()
        vim.cmd("normal! v")
        vim.cmd("normal! " .. keys)
      end
    end

    local function move_and_insert(motion)
      return function()
        vim.cmd("normal! " .. motion)
        if _G.is_editable_buffer and _G.is_editable_buffer(0) then
          vim.cmd("startinsert")
        end
      end
    end

    local selection_units = {
      {
        keys  = { left = { "<S-Left>" }, right = { "<S-Right>" } },
        left  = { motion = "h", atomic = true },
        right = { motion = "l", atomic = true },
      },
      {
        keys  = { left = { "<C-S-Left>", "<M-S-Left>" }, right = { "<C-S-Right>", "<M-S-Right>" } },
        left  = { motion = "b" },
        right = { motion = "w" },
      },
      {
        keys  = { left = { "<C-S-Home>" }, right = { "<C-S-End>" } },
        left  = { motion = "gg" },
        right = { motion = "G" },
      },
    }

    for _, unit in ipairs(selection_units) do
      for _, side in ipairs({ "left", "right" }) do
        local motion = unit[side].motion
        local atomic = unit[side].atomic

        local insert_rhs
        if side == "left" then
          insert_rhs = atomic and "<Esc>v" or ("<Esc>v" .. motion)
        else
          insert_rhs = atomic and "<Esc>lv" or ("<Esc>lv" .. motion)
        end

        for _, key in ipairs(unit.keys[side]) do
          map("n", key, visual_move(motion))
          map("i", key, insert_rhs)
          map("v", key, motion)
        end
      end
    end

    local vertical_selection = {
      ["<S-Up>"] = "k", ["<S-Down>"] = "j",
      ["<S-PageUp>"] = "<C-b>", ["<S-PageDown>"] = "<C-f>",
    }
    for key, motion in pairs(vertical_selection) do
      map("n", key, visual_move(motion))
      map("i", key, "<Esc>lv" .. motion)
      map("v", key, motion)
    end

    for _, key in ipairs({
      "<Left>", "<Right>", "<Up>", "<Down>",
      "<C-Left>", "<C-Right>", "<C-Home>", "<C-End>",
      "<PageUp>", "<PageDown>",
    }) do
      map("v", key, "<Esc>i")
    end

    map("n", "<Left>",  move_and_insert("h"))
    map("n", "<Right>", move_and_insert("l"))
    map("n", "<Up>",    move_and_insert("k"))
    map("n", "<Down>",  move_and_insert("j"))

    local plain_ctrl_moves = {
      ["<C-Left>"] = "b", ["<C-Right>"] = "w",
      ["<C-Home>"] = "gg", ["<C-End>"] = "G",
      ["<C-Up>"] = "{", ["<C-Down>"] = "}",
    }

    for key, motion in pairs(plain_ctrl_moves) do
      map("n", key, move_and_insert(motion))
      map("i", key, "<C-o>" .. motion)
    end

    map("v", "<C-Up>",   "{")
    map("v", "<C-Down>", "}")

    local function scroll_line_up()
      vim.cmd("normal! <C-y>")
    end

    local function scroll_line_down()
      vim.cmd("normal! <C-e>")
    end

    map("n", "<C-k>",    scroll_line_up,   { silent = true })
    map("n", "<C-j>",    scroll_line_down, { silent = true })
    map("v", "<C-k>",    scroll_line_up,   { silent = true })
    map("v", "<C-j>",    scroll_line_down, { silent = true })
    map("i", "<C-k>", function()
      return vim.api.nvim_replace_termcodes("<C-o><C-y>", true, false, true)
    end, { expr = true })
    map("i", "<C-j>", function()
      return vim.api.nvim_replace_termcodes("<C-o><C-e>", true, false, true)
    end, { expr = true })

    local function page_up_or_top()
      if vim.fn.line(".") <= vim.fn.winheight(0) then
        return vim.api.nvim_replace_termcodes("gg", true, false, true)
      else
        return vim.api.nvim_replace_termcodes("<C-b>", true, false, true)
      end
    end

    local function page_down_or_bottom()
      if vim.fn.line("$") - vim.fn.line(".") <= vim.fn.winheight(0) then
        return vim.api.nvim_replace_termcodes("G", true, false, true)
      else
        return vim.api.nvim_replace_termcodes("<C-f>", true, false, true)
      end
    end

    map("n", "<PageUp>",   page_up_or_top,      { expr = true })
    map("n", "<PageDown>", page_down_or_bottom, { expr = true })
    map("i", "<PageUp>", function()
      if vim.fn.line(".") <= vim.fn.winheight(0) then
        return vim.api.nvim_replace_termcodes("<C-o>gg", true, false, true)
      else
        return vim.api.nvim_replace_termcodes("<C-o><C-b>", true, false, true)
      end
    end, { expr = true })
    map("i", "<PageDown>", function()
      if vim.fn.line("$") - vim.fn.line(".") <= vim.fn.winheight(0) then
        return vim.api.nvim_replace_termcodes("<C-o>G", true, false, true)
      else
        return vim.api.nvim_replace_termcodes("<C-o><C-f>", true, false, true)
      end
    end, { expr = true })

    -- Seleccionar todo
    map("n", "<C-a>", "ggVG", { silent = true, desc = "Seleccionar todo" })
    map("i", "<C-a>", "<Esc>ggVG", { silent = true, desc = "Seleccionar todo" })

    -- Navegación de ventanas
    map("n", "<leader>h", "<C-w>h")
    map("n", "<leader>l", "<C-w>l")
    map("n", "<leader>j", "<C-w>j")
    map("n", "<leader>k", "<C-w>k")

    -- Guardar / Cerrar
    map("n", "<leader>w", ":w<CR>")
    map("n", "<leader>q", ":q<CR>")

    -- Navegación entre pestañas (CSI-u y notación estándar)
    local ctrl_tab = "\27[9;5u"
    local ctrl_shift_tab = "\27[9;6u"

    map({ "n", "i", "v" }, ctrl_tab, "<cmd>tabnext<CR>", { silent = true, desc = "Pestaña siguiente" })
    map({ "n", "i", "v" }, ctrl_shift_tab, "<cmd>tabprevious<CR>", { silent = true, desc = "Pestaña anterior" })
    map({ "n", "i", "v" }, "<C-Tab>", "<cmd>tabnext<CR>", { silent = true, desc = "Pestaña siguiente" })
    map({ "n", "i", "v" }, "<C-S-Tab>", "<cmd>tabprevious<CR>", { silent = true, desc = "Pestaña anterior" })
  '';
}

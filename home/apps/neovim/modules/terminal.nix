{ config, pkgs, ... }:
{
  programs.neovim.initLua = ''
    -- ==========================================================
    -- Terminal integrada
    -- ==========================================================
    local map = vim.keymap.set
    local terminal_state = {
      win = nil,
      buf = nil,
      cwd = nil,
      origin_win = nil,
    }

    local function current_file_dir()
      local file_dir = vim.fn.expand("%:p:h")
      if file_dir == "" then
        return vim.fn.getcwd()
      end
      return file_dir
    end

    local function has_real_file()
      return vim.fn.expand("%:p") ~= ""
    end

    local function open_terminal(cwd)
      terminal_state.origin_win = vim.api.nvim_get_current_win()
      vim.cmd("botright 12new")
      terminal_state.win = vim.api.nvim_get_current_win()
      terminal_state.cwd = cwd
      vim.wo[terminal_state.win].winfixheight = true
      vim.wo[terminal_state.win].number = false
      vim.wo[terminal_state.win].relativenumber = false
      vim.wo[terminal_state.win].signcolumn = "no"
      vim.api.nvim_win_set_height(terminal_state.win, 12)

      vim.fn.termopen(vim.o.shell, { cwd = cwd })
      terminal_state.buf = vim.api.nvim_get_current_buf()
      vim.bo[terminal_state.buf].bufhidden = "hide"

      vim.cmd("startinsert")
    end

    local function close_terminal()
      if terminal_state.win ~= nil and vim.api.nvim_win_is_valid(terminal_state.win) then
        vim.api.nvim_win_close(terminal_state.win, false)
      end

      if terminal_state.origin_win ~= nil and vim.api.nvim_win_is_valid(terminal_state.origin_win) then
        vim.api.nvim_set_current_win(terminal_state.origin_win)
      end

      terminal_state.win = nil
      terminal_state.buf = nil
      terminal_state.cwd = nil
      terminal_state.origin_win = nil
    end

    local function toggle_terminal()
      if not has_real_file() then
        vim.notify("Abre primero un archivo para usar la terminal integrada.", vim.log.levels.INFO)
        return
      end

      if terminal_state.win ~= nil and vim.api.nvim_win_is_valid(terminal_state.win) then
        close_terminal()
        return
      end

      open_terminal(current_file_dir())
    end

    vim.api.nvim_create_user_command("TermToggle", toggle_terminal, {})
    map({ "n", "v", "i", "t" }, "<C-lt>", toggle_terminal, { silent = true })
  '';
}

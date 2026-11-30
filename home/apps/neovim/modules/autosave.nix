{ config, pkgs, ... }:
{
  programs.neovim.initLua = ''
    -- ==========================================================
    -- Autoguardado + autoinsert al abrir buffers
    -- ==========================================================
    local autosave_timers = {}

    local function save_buffer(bufnr)
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end

      if vim.bo[bufnr].buftype ~= "" or not vim.bo[bufnr].modifiable or not vim.bo[bufnr].modified then
        return
      end

      pcall(vim.api.nvim_buf_call, bufnr, function()
        vim.cmd("silent! update")
      end)
    end

    local function schedule_autosave(bufnr)
      if vim.bo[bufnr].buftype ~= "" or not vim.bo[bufnr].modifiable then
        return
      end

      local timer = autosave_timers[bufnr]
      if timer ~= nil then
        timer:stop()
        timer:close()
      end

      timer = vim.loop.new_timer()
      autosave_timers[bufnr] = timer

      timer:start(700, 0, vim.schedule_wrap(function()
        if autosave_timers[bufnr] ~= timer then
          return
        end

        autosave_timers[bufnr] = nil
        save_buffer(bufnr)
        timer:stop()
        timer:close()
      end))
    end

    local function start_insert_on_file_buffer(ev)
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end

      if not vim.bo[ev.buf].modifiable then
        return
      end

      local name = vim.api.nvim_buf_get_name(ev.buf)
      if name == "" or vim.fn.isdirectory(name) == 1 then
        return
      end

      vim.schedule(function()
        if not (vim.api.nvim_buf_is_valid(ev.buf) and vim.api.nvim_get_current_buf() == ev.buf) then
          return
        end

        if vim.bo[ev.buf].filetype == "NvimTree" then
          return
        end

        vim.cmd("startinsert")
      end)
    end

    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "InsertLeave", "FocusLost", "BufLeave" }, {
      callback = function(ev)
        schedule_autosave(ev.buf)
      end,
    })

    vim.api.nvim_create_autocmd("BufUnload", {
      callback = function(ev)
        local timer = autosave_timers[ev.buf]
        if timer ~= nil then
          timer:stop()
          timer:close()
          autosave_timers[ev.buf] = nil
        end
      end,
    })

    vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
      callback = start_insert_on_file_buffer,
    })
  '';
}

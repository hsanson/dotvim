local opt = vim.opt_local

opt.linebreak = true

vim.keymap.set("n", "<localleader>rr", function()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.fn.filereadable(file) == 0 then
    vim.notify("Save the Markdown file before previewing", vim.log.levels.WARN)
    return
  end

  local previews = vim.g.mdd_preview_jobs or {}
  local job = previews[file]
  if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
    local clients = vim.fn.system({ "hyprctl", "-j", "clients" })
    if vim.v.shell_error ~= 0 then
      vim.notify("Failed to locate Markdown preview terminals", vim.log.levels.ERROR)
      return
    end
    local pid = vim.fn.jobpid(job)
    for _, client in ipairs(vim.json.decode(clients)) do
      if client.pid == pid then
        vim.fn.system({
          "hyprctl", "eval",
          'hl.dispatch(hl.dsp.focus({ window = "address:' .. client.address .. '" }))',
        })
        if vim.v.shell_error ~= 0 then
          vim.notify("Failed to focus Markdown preview terminal", vim.log.levels.ERROR)
        end
        break
      end
    end
    return
  end

  local terminal = vim.fn.jobstart({
    "xdg-terminal-exec", "--dir=" .. vim.fn.fnamemodify(file, ":h"), "--", "mdd", file,
  }, { detach = true })
  if terminal <= 0 then
    vim.notify("Failed to open Markdown preview terminal", vim.log.levels.ERROR)
  else
    -- shortcut: daemonizing terminals cannot be tracked, use window IDs if the default terminal changes to one.
    previews[file] = terminal
    vim.g.mdd_preview_jobs = previews
  end
end, { silent = true, desc = "Preview", buffer = true })

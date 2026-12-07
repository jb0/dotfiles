local M = {}

-- Default configuration
local config = {
  min_buffers = 2,
  session_dir = vim.fn.stdpath("state") .. "/sessions/",
  max_age_days = 60, -- 0 disables auto-pruning
}

-- Convert current working directory path into a safe filename
local function get_session_file()
  local cwd = vim.fn.getcwd()
  local filename = cwd:gsub("[\\/:]+", "%%") .. ".vim"
  return config.session_dir .. filename
end

-- Remove stale .vim session files outside the active working directory
local function prune_old_sessions()
  if not config.max_age_days or config.max_age_days <= 0 then
    return
  end

  local now = os.time()
  local max_age_sec = config.max_age_days * 86400
  local active_session = get_session_file()

  for _, path in ipairs(vim.fn.globpath(config.session_dir, "*.vim", false, true)) do
    if path ~= active_session and path:match("%.vim$") then
      local stat = vim.uv.fs_stat(path)
      if stat and stat.mtime and stat.mtime.sec and (now - stat.mtime.sec) > max_age_sec then
        os.remove(path)
      end
    end
  end
end

function M.setup(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})
  vim.fn.mkdir(config.session_dir, "p")
  prune_old_sessions()

  local group = vim.api.nvim_create_augroup("AutoSession", { clear = true })

  -- Auto-save or delete session on exit based on min_buffers
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      local file_buf_count = 0
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
          file_buf_count = file_buf_count + 1
        end
      end

      local session_file = get_session_file()
      if file_buf_count >= config.min_buffers then
        vim.cmd("mksession! " .. vim.fn.fnameescape(session_file))
      elseif vim.fn.filereadable(session_file) == 1 then
        os.remove(session_file)
      end
    end,
  })

  -- Auto-restore session when launching `nvim` with no file arguments
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    nested = true,
    callback = function()
      if vim.fn.argc() == 0 then
        local session_file = get_session_file()
        if vim.fn.filereadable(session_file) == 1 then
          vim.cmd("source " .. vim.fn.fnameescape(session_file))
        end
      end
    end,
  })
end

return M

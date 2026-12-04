local terminal = "com.superlogical.terminal"
local directions = { h = "left", j = "down", k = "up", l = "right" }
local bytes = { h = "\008", j = "\010", k = "\011", l = "\012" }

-- nvim_eval waits while a mapping prefix is pending. Check the fast mode API
-- first so the original key can reach Neovim before the mapping times out.
local nvim_navigation = [[
local channel = vim.fn.sockconnect("pipe", vim.env.REX_NAV_NVIM_SOCKET, { rpc = true })
local mode = vim.rpcrequest(channel, "nvim_get_mode")
if not mode.blocking then
  io.write(vim.rpcrequest(channel, "nvim_eval", vim.env.REX_NAV_NVIM_EXPR))
end
]]

local function navigate_on_host(ctx, args)
  -- The invoking server cannot open a socket on the pane's host.
  local host = rex.server(ctx.server)
  if not host.call("session.attach", { session_id = ctx.session_id }) then return false end
  local reply = host.call("client.action", {
    action = "navigate_window", origin = "api", args = args,
    session_id = ctx.session_id, block_id = ctx.block_id,
  })
  if not reply then return false end
  for _, action in ipairs(reply.client_actions or {}) do
    rex.client.queue(action.action, action.args)
  end
  return true
end

local function focused_block(view)
  for _, window in ipairs(view and view.windows or {}) do
    if window.window_id == view.active_window_id then
      return window.focused_block_id
    end
  end
end

local function focus_pane(ctx, direction)
  local before = rex.session.view()
  if focused_block(before) ~= ctx.block_id then return false end
  local result = rex.session.focus_direction({ direction = direction, wrap = false })
  if not result or result.revision == before.revision then return false end
  local after = focused_block(rex.session.view())
  return after ~= nil and after ~= ctx.block_id
end

local function navigate(ctx, key)
  local direction = directions[key]
  if not direction then error("Expected h, j, k, or l", 0) end
  if not ctx.block_id then return false end

  local process = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  local foreground = process and process.foreground
  local name = foreground and (foreground.name or foreground.path or "") or ""
  name = name:match("([^/]+)$") or name

  if name == "nvim" or name == "nvimdiff" then
    local remote = ctx.server and ctx.server ~= ""
    if remote and navigate_on_host(ctx, { key = key }) then return true end

    local pid = foreground.pid
    local uid = foreground.user_id
    local path = not remote and pid and uid and ("/tmp/rex-nvim-" .. uid .. "/" .. pid)
    local file = path and io.open(path, "r")
    local socket
    local rpc_pid = pid
    if file then
      socket = file:read("*l")
      rpc_pid = tonumber(file:read("*l")) or pid
      file:close()
    end
    if socket and socket ~= "" then
      local expression = string.format('v:lua.rex_navigate_window("%s", %d)', key, rpc_pid)
      local result = rex.exec({ foreground.path or "nvim", "--headless", "-u", "NONE", "-i", "NONE",
        "-c", "lua " .. nvim_navigation, "-c", "qa" }, {
        timeout = 0.5,
        env = { REX_NAV_NVIM_SOCKET = socket, REX_NAV_NVIM_EXPR = expression },
      })
      local outcome = result and result.ok and result.stdout:match("^%s*(%a+)%s*$")
      if outcome == "moved" then return true end
      if outcome == "edge" then return focus_pane(ctx, direction), true end
    end
    -- Existing editors and prompts keep receiving their original control key.
    return false, true
  end

  if name:match("^tmux") or name == "vim" or name == "vimdiff" or name == "view" or name == "ssh" then
    return false, true
  end

  return focus_pane(ctx, direction), process ~= nil
end

rex.action{
  name = "navigate_window",
  title = "Navigate Editor Window or Pane",
  args = { key = "string" },
  repeats = true,
  run = function(ctx, args)
    local handled, is_terminal = navigate(ctx, args.key)
    -- An explicit action has no original key event to pass through.
    if not handled and is_terminal then
      local _, err = rex.block.call(terminal, "write", { block_id = ctx.block_id, data = bytes[args.key] })
      if err then error(err, 0) end
    end
  end,
}

for key in pairs(directions) do
  rex.bind("ctrl+" .. key, function(ctx)
    local handled = navigate(ctx, key)
    return handled
  end)
end

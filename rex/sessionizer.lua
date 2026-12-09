-- Project sessionizer: what tmux-sessionizer did, done the Rex way.
--
-- Ctrl+F lists the git repos under ~/code in the command palette. Picking
-- one switches to the session labelled with the repo's folder name, and
-- creates it first, with a shell in the repo, when there isn't one.
--
-- Pass dir to skip the picker: rex do sessionizer dir=$HOME/code/dotfiles

local home = os.getenv("HOME")
local projects_root = home .. "/code"

local function basename(path)
  return (path:match("([^/]+)/*$"))
end

-- Git repos up to two levels under projects_root. A repo is a folder holding
-- .git, which is a directory in a clone and a file in a worktree.
local function find_repos()
  local r, err = rex.exec({
    "/usr/bin/find", projects_root,
    "-mindepth", "2", "-maxdepth", "3", "-name", ".git",
  }, { timeout = 10 })
  if r == nil then error(err, 0) end
  if not r.ok then error("find: " .. r.stderr, 0) end

  local repos = {}
  for line in r.stdout:gmatch("[^\n]+") do
    repos[#repos + 1] = line:sub(1, -#"/.git" - 1)
  end
  table.sort(repos)
  return repos
end

-- Session IDs by label. The first session wins when two share a label.
local function sessions_by_label()
  local res, err = rex.call("session.list")
  if res == nil then error(err, 0) end

  local ids = {}
  for _, s in ipairs(res.sessions or {}) do
    if ids[s.label] == nil then ids[s.label] = s.session_id end
  end
  return ids
end

local function pick_repo()
  local items = {}
  for _, repo in ipairs(find_repos()) do
    items[#items + 1] = {
      id       = repo,
      title    = basename(repo),
      subtitle = "~" .. repo:sub(#home + 1),
      icon     = "folder",
    }
  end

  local dir, why, detail = rex.ui.pick{
    title       = "Open project",
    placeholder = "Filter projects",
    items       = items,
  }
  if dir == nil and why ~= "cancelled" then
    error("project picker: " .. why .. (detail and (" " .. detail) or ""), 0)
  end
  return dir
end

rex.action{
  name        = "sessionizer",
  title       = "Open Project…",
  description = "Pick a git repo under ~/code and switch to its session, creating it if needed.",
  category    = "Sessions",
  keywords    = "project repo session sessionizer tmux",
  args        = { dir = "string?" },
  run         = function(ctx, args)
    local dir = args.dir or pick_repo()
    if dir == nil then return end

    -- Look sessions up after the pick: the person may take a while.
    local name = basename(dir)
    local session_id = sessions_by_label()[name]
    local created = false
    if session_id == nil then
      local res, err = rex.call("session.create", {
        label = name,
        initial_windows = { {
          layout = rex.layout.block{
            flavor  = "com.superlogical.terminal.shell",
            options = { cwd = dir },
          },
        } },
      })
      if res == nil then error(err, 0) end
      session_id = res.session_id
      created = true
    end

    rex.client.queue("session.select", { session_id = session_id })
    return { session_id = session_id, label = name, created = created }
  end,
}

rex.bind("ctrl+f", "sessionizer")

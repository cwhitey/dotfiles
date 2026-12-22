-- Rex config migrated from Herdr and Ghostty.
-- Neither source had key bindings to migrate; Rex defaults apply.

-- Resume omp agent sessions after a server restart. omp reports
-- `omp --restore <session.jsonl>` via the Program Resume Protocol; Rex ships no
-- built-in rule for it, so trust it only for session files under omp's store.
-- omp reports its absolute path, and Rex 1.0.1 doesn't match that report to the
-- bare name "omp" (no_rule), so the Homebrew path is listed explicitly.
rex.set("resume.trust.omp", {
  command = { { "omp", "/opt/homebrew/bin/omp" }, "--restore", rex.match.under("~/.omp/agent/sessions") },
})

-- Emacs-style window (pane) and tab commands, behind the C-x prefix.
-- Panes play the role of Emacs windows; Rex tabs play the role of tab-bar tabs.

-- C-x o / C-x O: other-window, forwards and backwards
rex.bind("ctrl+x>o", "pane.focus_next")
rex.bind("ctrl+x>shift+o", "pane.focus_previous")

-- C-x 2 / C-x 3: split-window-below / split-window-right
rex.bind("ctrl+x>2", "pane.split", { direction = "down" })
rex.bind("ctrl+x>3", "pane.split", { direction = "right" })

-- C-x 0: delete-window (closes the pane and its program)
rex.bind("ctrl+x>0", "pane.close")

-- C-x 1: delete-other-windows. Zoom is the non-destructive equivalent;
-- press it again to restore the layout.
rex.bind("ctrl+x>1", "pane.zoom")

-- C-x +: balance-windows
rex.bind("ctrl+x>shift+=", "pane.balance")

-- C-x t ...: tab-bar-mode commands
rex.bind("ctrl+x>t>2", "client.tab.new")
rex.bind("ctrl+x>t>0", "client.tab.close")
rex.bind("ctrl+x>t>o", "client.tab.next")
rex.bind("ctrl+x>t>shift+o", "client.tab.previous")
rex.bind("ctrl+x>t>r", "client.tab.rename")

-- Once C-x starts a sequence it no longer reaches the terminal, so
-- press C-x twice to send one C-x through (for emacs -nw, readline, etc.).
rex.bind("ctrl+x>ctrl+x", "pane.send_key", { key = "ctrl+x" })

-- C-x b: switch-to-buffer equivalent. Go to Anything searches panes, tabs, sessions and agents.
rex.bind("ctrl+x>b", "pane.go_to")

-- Worktree: New… — open a new tab in the focused pane's directory and run
-- `wt switch --create` there; wt's shell integration moves the tab into the new worktree.
-- Scripts can skip the prompts by passing args, e.g. ~/.config/rex/bin/rex-worktree-fork:
--   rex -C <app> do worktree_new branch=feature/x cwd=/path/to/repo command='omp --fork …'
-- `command` is shell text the new tab runs once it is in the worktree; `env` is extra
-- environment for the tab's shell.
rex.action{
  name        = "worktree_new",
  title       = "Worktree: New…",
  description = "Open a new tab and create a git worktree with wt in it",
  category    = "Git",
  keywords    = "worktree wt git branch new create tab",
  args        = { branch = "string?", cwd = "string?", command = "string?", env = "object?" },
  run = function(ctx, args)
    local terminal = "com.superlogical.terminal"

    -- The repo is wherever the focused pane is working. Try the foreground program's
    -- directory, then its parent shells'; if none is in a repo, ask.
    local env = { PATH = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" }
    local function in_repo(dir)
      local r = rex.exec({ "git", "rev-parse", "--show-toplevel" }, { cwd = dir, env = env })
      return r ~= nil and r.ok
    end

    local cwd = args.cwd
    if cwd then
      if not in_repo(cwd) then error("worktree_new: " .. cwd .. " is not inside a git repository") end
    else
      local proc = rex.block.call(terminal, "process", {})
      local candidates = {}
      if proc.foreground and proc.foreground.cwd then candidates[#candidates + 1] = proc.foreground.cwd end
      for _, p in ipairs(proc.ancestors or {}) do
        if p.cwd then candidates[#candidates + 1] = p.cwd end
      end
      for _, dir in ipairs(candidates) do
        if in_repo(dir) then cwd = dir break end
      end

      if not cwd then
        local dir = rex.ui.input{
          title       = "Not in a git repo. Repo directory?",
          placeholder = "~/development/…",
          value       = (proc.home or "") .. "/",
          confirm     = "Use this directory",
        }
        if dir == nil or dir == "" then return end
        dir = dir:gsub("^~", proc.home or "~")
        if not in_repo(dir) then
          rex.log("error", "worktree_new: " .. dir .. " is not inside a git repository")
          return
        end
        cwd = dir
      end
    end

    local branch = args.branch or rex.ui.input{
      title       = "New worktree branch",
      placeholder = "feature/…",
      confirm     = "Create worktree",
    }
    if branch == nil or branch == "" then return end

    local quoted = "'" .. branch:gsub("'", "'\\''") .. "'"
    local input = "wt switch --create " .. quoted
    if args.command then input = input .. " && " .. args.command end
    local win = rex.session.new_window{
      window_label = branch,
      layout = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { cwd = cwd, env = args.env, initial_input = input .. "\r" },
      },
    }

    -- Queued actions run as soon as this function returns, which can be before the app
    -- has heard about the new tab, so selecting it failed or landed on the old last tab.
    -- Give the app a moment (rex.sleep isn't available in config actions), then select
    -- the new tab by ID rather than by position.
    rex.exec({ "/bin/sleep", "0.4" })
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = win.window_id })
  end,
}

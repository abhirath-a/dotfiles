-- ~/.config/rex/init.lua
-- tmux-style keybindings for Superlogical Rex
-- Prefix: Ctrl+B (change PREFIX below to "ctrl+a" for screen-style muscle memory)
--
-- Apply:    rex config check && rex config reload   (run on the server machine)
-- Inspect:  rex keymap

local PREFIX = "ctrl+space"

local function p(key, action, args)
  rex.bind(PREFIX .. ">" .. key, action, args)
end

---------------------------------------------------------------------------
-- Prefix passthrough: press it twice to send it to the program
---------------------------------------------------------------------------
p(PREFIX, "pane.send_key", { key = PREFIX })

---------------------------------------------------------------------------
-- Tabs (tmux "windows")
---------------------------------------------------------------------------
p("c",        "client.tab.new")
p("n",        "client.tab.next")
p("p",        "client.tab.previous")
p(",",        "client.tab.rename")
p("shift+7",  "client.tab.close")          -- &
p(".",        "client.tab.move")

-- prefix + 1..9 jumps to a tab.
-- NOTE: verify whether Rex indexes from 0 or 1 with `rex -C <client> actions`;
-- if it's 0-based, change `index = i` to `index = i - 1`.
for i = 1, 9 do
  p(tostring(i), "client.tab.goto", { index = i })
end

---------------------------------------------------------------------------
-- Panes: splitting
---------------------------------------------------------------------------
p("shift+5",  "pane.split", { direction = "right" })  -- %
p("shift+'",  "pane.split", { direction = "down" })   -- "
p("shift+\\", "pane.split", { direction = "right" })  -- |  (the sane alias)
p("-",        "pane.split", { direction = "down" })   -- -

---------------------------------------------------------------------------
-- Panes: focus
---------------------------------------------------------------------------
p("left",  "pane.focus.left")
p("right", "pane.focus.right")
p("up",    "pane.focus.up")
p("down",  "pane.focus.down")
p("h",     "pane.focus.left")
p("j",     "pane.focus.down")
p("k",     "pane.focus.up")
p("l",     "pane.focus.right")
p("o",     "pane.focus_next")
p(";",     "pane.focus_previous")
p("q",     "pane.go_to")                  -- closest thing to display-panes

---------------------------------------------------------------------------
-- Panes: layout and lifecycle
---------------------------------------------------------------------------
p("z",        "pane.zoom")
p("x",        "pane.close")
p("shift+1",  "pane.move_to_new_tab")     -- !  (break-pane)
p("shift+[",  "pane.move.left")           -- {  (swap-pane -U, roughly)
p("shift+]",  "pane.move.right")          -- }  (swap-pane -D, roughly)
p("space",    "pane.balance")             -- even out the layout
p("shift+4",  "pane.rename")              -- $ is session rename in tmux; see below
p("f",        "pane.new_floating")        -- bonus: popup-style floating pane

---------------------------------------------------------------------------
-- Resize: tmux-like prefix+Ctrl+arrow plus a sticky resize mode (prefix R)
---------------------------------------------------------------------------
p("ctrl+left",  "pane.resize", { direction = "left" })
p("ctrl+right", "pane.resize", { direction = "right" })
p("ctrl+up",    "pane.resize", { direction = "up" })
p("ctrl+down",  "pane.resize", { direction = "down" })

rex.mode("resize", { exclusive = true })
p("shift+r", "client.mode.enter", { name = "resize" })

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right",
                        left = "left", down = "down", up = "up", right = "right" }) do
  rex.bind("resize/" .. key,            "pane.resize", { direction = dir })
  rex.bind("resize/shift+" .. key,      "pane.resize", { direction = dir, amount = 15 })
end
rex.bind("resize/=",     "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q",     "client.mode.exit")
-- Escape also exits the mode by default.

---------------------------------------------------------------------------
-- Copy mode / scrollback
---------------------------------------------------------------------------
p("[",       "pane.copy_mode.enter")      -- Bleeding Edge in current beta
p("]",       "pane.paste")
p("pageup",  "client.scroll.page_up")

---------------------------------------------------------------------------
-- Sessions
---------------------------------------------------------------------------
p("s",        "session.switch")
p("shift+9",  "session.previous")         -- (
p("shift+0",  "session.next")             -- )
p("shift+c",  "session.new")
p("ctrl+r",   "session.rename")           -- tmux uses $, which we gave to pane.rename

---------------------------------------------------------------------------
-- Misc
---------------------------------------------------------------------------
p("shift+;", "client.palette.toggle")     -- :  command prompt -> command palette
p("r",       "client.config.reload")      -- the classic "source-file" binding

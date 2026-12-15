{
  config,
  lib,
  pkgs,
}: let
  # border = ./ttt.png;
  # border = ./commonalityYellowBorderDeco.png;
  border = ./commonalityGruvboxBorderDeco.png;
  # border = ./commonalityGoldenBorderDecoration.png;
in ''
  ------------------
  ---- MONITORS ----
  ------------------

  -- See https://wiki.hypr.land/Configuring/Basics/Monitors/
  hl.monitor({
      output   = "",
      mode     = "1920x1080@144",
      position = "auto",
      scale    = "1",
  })


  ---------------------
  ---- MY PROGRAMS ----
  ---------------------

  local terminal      = "wezterm"
  local fileManager   = "dolphin"
  local menu          = "pkill bemenu || bemenu-run -i -c -l 5 -W 0.4 -p 'run:'"
  -- local switchWindows = "vicinae vicinae://launch/wm/switch-windows"
  local switchWindows = "switch-windows"
  local clipboard     = "copyq toggle"
  -- local wallSwitch    =
  -- "awww img $(find ~/Pictures/Wallpapers -type f -printf '%T@ %p\n' | sort -rn | cut -d' ' -f2- | rofi -dmenu -i -show-icons -theme '~/.config/rofi/wallpaper.rasi' -p 'Pick a wallpaper...')"
  local wallSwitch    = "sh -c 'qs ipc --pid \"$(pgrep -nf \"[q]uickshell\")\" call wallpaper toggle 2>/dev/null || wallpaper-picker-xorg'"

  -------------------
  ---- AUTOSTART ----
  -------------------

  hl.on("hyprland.start", function()
      hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
      hl.exec_cmd("${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init")
      hl.exec_cmd("polkit-auth-gnome")
      hl.exec_cmd("opensnitch-ui")
      hl.exec_cmd("copyq --start-server")
      hl.exec_cmd("qs -c ~/.config/qs-awesome/")
      hl.exec_cmd("awww-daemon")
      hl.exec_cmd("awww img ~/.current_wallpaper")
      hl.exec_cmd("vicinae server")
      hl.exec_cmd("kdeconnectd")
      hl.exec_cmd("syncthingtray --wait")
      hl.exec_cmd("xrdb -merge ~/.Xresources")
      hl.exec_cmd("emacs --fg-daemon")
  end)

  -----------------------
  ----- PERMISSIONS -----
  -----------------------

  -- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
  -- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
  -- for security reasons

  -- hl.config({
  --   ecosystem = {
  --     enforce_permissions = true,
  --   },
  -- })

  -- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
  -- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
  -- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


  -----------------------
  ---- LOOK AND FEEL ----
  -----------------------

  hl.config({
      general = {
          gaps_in          = 5,
          gaps_out         = 20,
          border_size      = 2,
          col              = {
              -- active_border   = { colors = { "#39B8B0", "#B48AD9" }, angle = 45 },
              active_border   = "${config.lib.stylix.colors.withHashtag.base0D}",
              inactive_border = "${config.lib.stylix.colors.withHashtag.base03}",
          },
          resize_on_border = true,
          allow_tearing    = false,
          layout           = "dwindle",
      },
      decoration = {
          -- rounding         = 10,
          -- rounding_power   = 2,
          rounding = 0,
          active_opacity   = 1.0,
          inactive_opacity = 1.0,
          shadow           = {
              enabled      = true,
              range        = 4,
              render_power = 3,
          },
          blur             = {
              enabled        = false,
              ignore_opacity = false,
              xray           = true,
              -- size     = 3,
              -- passes   = 1,
              -- size     = 8,
              -- passes   = 1,
              size           = 3,
              passes         = 4,
          },
      },
      animations = {
          enabled = false,
      },
  })

  -- hl.layer_rule({ match = { namespace = "quickshell" }, blur = true, })

  ------------

  -- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
  hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
  hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
  hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
  hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
  hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

  -- Default springs
  hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

  hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
  hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
  hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
  hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
  hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
  hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
  hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
  hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
  hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
  hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
  hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
  hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
  hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
  hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
  hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
  hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
  hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

  -- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
  -- "Smart gaps" / "No gaps when only"
  -- uncomment all if you wish to use that.
  -- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
  -- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
  -- hl.window_rule({
  --     name  = "no-gaps-wtv1",
  --     match = { float = false, workspace = "w[tv1]" },
  --     border_size = 0,
  --     rounding    = 0,
  -- })
  -- hl.window_rule({
  --     name  = "no-gaps-f1",
  --     match = { float = false, workspace = "f[1]" },
  --     border_size = 0,
  --     rounding    = 0,
  -- })


  hl.workspace_rule({ workspace = "3", layout = "dwindle" })

  -- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
  hl.config({
      dwindle = {
          preserve_split = true, -- You probably want this
      },
  })

  -- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
  hl.config({
      master = {
          new_status = "master",
      },
  })

  -- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
  hl.config({
      scrolling = {
          -- fullscreen_on_one_column = true,
          direction = "up",
          column_width = 1,
      },
  })

  ----------------
  ----  MISC  ----
  ----------------

  hl.config({
      misc = {
          force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
          disable_hyprland_logo   = false,
          -- float_force_onscreen    = 1,
      },
  })

  ---------------
  ---- INPUT ----
  ---------------

  hl.config({
      input = {
          kb_layout                   = "secondcoming",
          -- kb_variant   = "",
          -- kb_model     = "",
          -- kb_options   = "",
          -- kb_rules     = "",

          follow_mouse                = 2,
          float_switch_override_focus = 0,
          special_fallthrough         = true,
          numlock_by_default          = true,

          sensitivity                 = 0, -- -1.0 - 1.0, 0 means no modification.
          accel_profile               = "flat",

          touchpad                    = {
              natural_scroll = false,
          },
      },
  })

  hl.gesture({
      fingers = 3,
      direction = "horizontal",
      action = "workspace"
  })

  -- Example per-device config
  -- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
  hl.device({
      name        = "epic-mouse-v1",
      sensitivity = -0.5,
  })


  ---------------------
  ---- KEYBINDINGS ----
  ---------------------

  local mainMod = "SUPER" -- Sets "Windows" key as main modifier

  -- Maximize
  hl.bind(mainMod .. " + m", hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "toggle", }))
  hl.bind(mainMod .. " + SHIFT + m", hl.dsp.window.fullscreen_state({ internal = 1, client = 0, action = "toggle", }))

  -- must have
  hl.bind(" Print", hl.dsp.exec_cmd("wl-ss"))
  hl.bind(mainMod .. " + SHIFT + e", hl.dsp.exec_cmd("hyprpicker"))
  hl.bind(mainMod .. " + i", hl.dsp.exec_cmd("wl-ss-region"))
  hl.bind(mainMod .. " + SHIFT + i", hl.dsp.exec_cmd("wl-ocr"))
  hl.bind(mainMod .. " + z", hl.dsp.exec_cmd("miru"))
  hl.bind(mainMod .. " + w", hl.dsp.exec_cmd(switchWindows))
  hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
  hl.bind(mainMod .. " + c", hl.dsp.exec_cmd(clipboard))
  hl.bind(mainMod .. " + b", hl.dsp.exec_cmd("bookmarks"))
  hl.bind(mainMod .. " + SHIFT + w", hl.dsp.exec_cmd(wallSwitch))
  hl.bind(mainMod .. " + g", hl.dsp.exec_cmd(fileManager))
  hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menu))
  hl.bind(mainMod .. " + a", hl.dsp.exec_cmd("pkill wl-kbptr || wl-kbptr"))
  hl.bind(mainMod .. " + p", hl.dsp.window.pin({ action = "toggle" }))

  -- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
  local closeWindowBind = hl.bind(mainMod .. " + q", hl.dsp.window.close())
  -- closeWindowBind:set_enabled(false)
  hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
  hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
  -- hl.bind(mainMod .. " + q", hl.dsp.window.pseudo())

  hl.bind("SUPER + SHIFT + P", hl.dsp.window.pin())

  -- hl.bind("SUPER + G", hl.dsp.submap("group_management"), { description = "Enter a group management submap" })

  local map = function(key, action, description)
      hl.bind(key, function()
          hl.dispatch(action)
          hl.dispatch(hl.dsp.submap("reset"))
      end, { description = description })
  end

  hl.define_submap("group_management", function()
      map("g", hl.dsp.group.toggle(), "Toggle window group")

      map("t", hl.dsp.window.move({ into_group = "l" }), "Move window into a group on the left")
      map("r", hl.dsp.window.move({ into_group = "d" }), "Move window into a group on the bottom")
      map("l", hl.dsp.window.move({ into_group = "u" }), "Move window into a group on the top")
      map("d", hl.dsp.window.move({ into_group = "r" }), "Move window into a group on the right")

      map("e", hl.dsp.window.move({ out_of_group = true }), "Move window out of group")

      map("n", hl.dsp.group.next(), "Next window in group")
      map("p", hl.dsp.group.prev(), "Previous window in group")

      map("f", hl.dsp.group.move_window(), "Move window forward in the group order")
      map("b", hl.dsp.group.move_window({ forward = false }), "Move window backward in the group order")

      -- map("t", hl.dsp.group.lock_active(), "Toggle group lock")

      for i = 1, 10 do
          map(tostring(i % 10), hl.dsp.group.active({ index = i }), "Focus window " .. i .. " in a group")
      end

      hl.bind("escape", hl.dsp.submap("reset"), { description = "Quit submap" })
  end)

  hl.bind("SUPER + v", hl.dsp.submap("resize"))

  hl.define_submap("resize", function()
      hl.bind("right", hl.dsp.window.resize({
          x = 20,
          y = 0,
          relative = true
      }), { repeating = true })

      hl.bind("left", hl.dsp.window.resize({
          x = -20,
          y = 0,
          relative = true
      }), { repeating = true })

      hl.bind("up", hl.dsp.window.resize({
          x = 0,
          y = -20,
          relative = true
      }), { repeating = true })

      hl.bind("down", hl.dsp.window.resize({
          x = 0,
          y = 20,
          relative = true
      }), { repeating = true })

      hl.bind("d", hl.dsp.window.resize({
          x = 20,
          y = 0,
          relative = true
      }), { repeating = true })

      hl.bind("t", hl.dsp.window.resize({
          x = -20,
          y = 0,
          relative = true
      }), { repeating = true })

      hl.bind("l", hl.dsp.window.resize({
          x = 0,
          y = -20,
          relative = true
      }), { repeating = true })

      hl.bind("r", hl.dsp.window.resize({
          x = 0,
          y = 20,
          relative = true
      }), { repeating = true })

      hl.bind("escape", hl.dsp.submap("reset"))
      hl.bind("return", hl.dsp.submap("reset"))
  end)


  local MAX_ZOOM = 3
  local MIN_ZOOM = 1
  local ZOOM_TOGGLE_FACTOR = 1.5

  ---@param offset number
  ---@return nil
  local function zoom(offset)
      local current = hl.get_config("cursor.zoom_factor")
      if offset ~= nil then
          current = current + offset
      elseif current ~= MIN_ZOOM then
          current = MIN_ZOOM
      else
          current = ZOOM_TOGGLE_FACTOR
      end
      current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
      hl.config({ cursor = { zoom_factor = current } })
  end

  hl.bind("SUPER + X", function()
      if hl.get_workspace("special:minimized") then
          hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace(), window = "tag:minimized" }))
          hl.dispatch(hl.dsp.window.clear_tags({ window = "tag:minimized" }))
      else
          hl.dispatch(hl.dsp.window.tag({ tag = "minimized", window = hl.get_active_window() }))
          hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
      end
  end)

  hl.on("window.open", function(w)
      if w.class ~= "firefox" then return end
      if w.initial_title ~= "Mozilla Firefox" then return end

      local ff_windows = hl.get_windows({ class = "firefox" })
      if #ff_windows <= 1 then return end

      hl.dispatch(hl.dsp.window.float({ action = "set", window = w }))

      local sub
      sub = hl.on("window.title", function(tw)
          if tw.address ~= w.address then return end
          if tw.title == ""
              or tw.title == "Mozilla Firefox"
              or tw.title == "about:blank"
              or tw.title:match("^about:.*Mozilla Firefox$") then
              return
          end

          sub:remove()

          if tw.title:match("^Extension:") then
              hl.dispatch(hl.dsp.window.resize({ x = 800, y = 600, window = tw }))
              hl.dispatch(hl.dsp.window.center({ window = tw }))
              hl.dispatch(hl.dsp.focus({ window = tw }))
          else
              hl.dispatch(hl.dsp.window.float({ action = "unset", window = tw }))
          end
      end)
  end)

  hl.window_rule({
      name = "privacy-browsers-float",
      match = { class = "^(Tor Browser|Mullvad Browser)$" },
      float = true,
      center = true,
      fullscreen_state = "0 0",
      suppress_event = "maximize",
  })

  hl.window_rule({
      name = "copyq-float",
      match = { class = "^(com.github.hluk.copyq)$" },
      float = true,
      center = true,
      fullscreen_state = "0 0",
      suppress_event = "maximize",
  })

  hl.window_rule({
  name = "ueberzugg",
      match = { class = "^ueberzugpp_.*$" },
      float = true,
      center = false,
      no_initial_focus = true,
  })

  -- Move focus with mainMod + arrow keys
  hl.bind(mainMod .. " + t", hl.dsp.focus({ direction = "left" }))
  hl.bind(mainMod .. " + d", hl.dsp.focus({ direction = "right" }))
  hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "up" }))
  hl.bind(mainMod .. " + r", hl.dsp.focus({ direction = "down" }))
  -- Swap
  hl.bind(mainMod .. " + SHIFT + t", hl.dsp.window.swap({ direction = "l" }), { description = "Swap tiled window left" })
  hl.bind(mainMod .. " + SHIFT + d", hl.dsp.window.swap({ direction = "r" }), { description = "Swap tiled window right" })
  hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.swap({ direction = "u" }), { description = "Swap tiled window up" })
  hl.bind(mainMod .. " + SHIFT + r", hl.dsp.window.swap({ direction = "d" }), { description = "Swap tiled window down" })

  hl.bind(mainMod .. " + n", hl.dsp.window.cycle_next({
      next = true,
      tiled = true,
      floating = true,
  }))

  hl.bind(mainMod .. " + p", hl.dsp.window.cycle_next({
      next = false,
      tiled = true,
      floating = true,
  }))


  -- Switch workspaces with mainMod + [0-9]
  -- Move active window to a workspace with mainMod + SHIFT + [0-9]
  for i = 1, 10 do
      local key = i % 10 -- 10 maps to key 0
      hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
      hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
  end

  -- Example special workspace (scratchpad)
  -- hl.bind(mainMod .. " + N", hl.dsp.workspace.toggle_special("magic"))
  -- hl.bind(mainMod .. " + SHIFT + N", hl.dsp.window.move({ workspace = "special:magic" }))

  -- hl.bind(mainMod .. " + left", hl.dsp.focus({ workspace = "e+1" }))
  -- hl.bind(mainMod .. " + down",   hl.dsp.focus({ workspace = "e-1" }))

  -- Move/resize windows with mainMod + LMB/RMB and dragging
  hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
  hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

  -- Laptop multimedia keys for volume and LCD brightness
  hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
      { locked = true, repeating = true })
  hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
      { locked = true, repeating = true })
  hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
      { locked = true, repeating = false })
  hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
      { locked = true, repeating = false })
  hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
  hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

  -- Requires playerctl
  hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
  hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
  hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
  hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })


  --------------------------------
  ---- WINDOWS AND WORKSPACES ----
  --------------------------------

  -- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
  -- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

  -- Example window rules that are useful

  local suppressMaximizeRule = hl.window_rule({
      -- Ignore maximize requests from all apps. You'll probably like this.
      name           = "suppress-maximize-events",
      match          = { class = ".*" },

      suppress_event = "maximize",
  })
  -- suppressMaximizeRule:set_enabled(false)

  hl.window_rule({
      -- Fix some dragging issues with XWayland
      name     = "fix-xwayland-drags",
      match    = {
          class      = "^$",
          title      = "^$",
          xwayland   = true,
          float      = true,
          fullscreen = false,
          pin        = false,
      },

      no_focus = true,
  })

  -- Layer rules also return a handle.
  -- local overlayLayerRule = hl.layer_rule({
  --     name  = "no-anim-overlay",
  --     match = { namespace = "^my-overlay$" },
  --     no_anim = true,
  -- })
  -- overlayLayerRule:set_enabled(false)

  -- Hyprland-run windowrule
  hl.window_rule({
      name  = "move-hyprland-run",
      match = { class = "hyprland-run" },

      move  = "20 monitor_h-120",
      float = true,
  })

  hl.window_rule({
      name  = "simplex",
      match = {
          class = "chat-simplex-desktop-MainKt",
      },
      float = true,
  })

  hl.layer_rule({
      match = { namespace = "vicinae" },
      name = "vicinae-blur",
      blur = true,
      ignore_alpha = 0,
  })

  -- Floating
  hl.window_rule({ match = { title = "^(Open File)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Open File)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(Select a File)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Select a File)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(Choose wallpaper)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Choose wallpaper)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(Choose wallpaper)(.*)$" }, size = { "(monitor_w*0.60)", "(monitor_h*0.65)" } })
  hl.window_rule({ match = { title = "^(Open Folder)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Open Folder)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(Save As)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Save As)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(Library)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(Library)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(File Upload)(.*)$" }, center = true })
  hl.window_rule({ match = { title = "^(File Upload)(.*)$" }, float = true })
  hl.window_rule({ match = { title = "^(.*)(wants to save)$" }, center = true })
  hl.window_rule({ match = { title = "^(.*)(wants to save)$" }, float = true })
  hl.window_rule({ match = { title = "^(.*)(wants to open)$" }, center = true })
  hl.window_rule({ match = { title = "^(.*)(wants to open)$" }, float = true })
  hl.window_rule({ match = { class = "^(blueberry\\.py)$" }, float = true })
  hl.window_rule({ match = { class = "^(guifetch)$" }, float = true }) -- FlafyDev/guifetch
  hl.window_rule({ match = { class = "^(com.saivert.pwvucontrol)$" }, float = true })
  hl.window_rule({ match = { class = "^(com.saivert.pwvucontrol)$" }, size = { "(monitor_w*0.45)", "(monitor_h*0.45)" } })
  hl.window_rule({ match = { class = "^(com.saivert.pwvucontrol)$" }, center = true })
  hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true })
  hl.window_rule({ match = { class = "^(pavucontrol)$" }, size = { "(monitor_w*0.45)", "(monitor_h*0.45)" } })
  hl.window_rule({ match = { class = "^(pavucontrol)$" }, center = true })
  hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, float = true })
  hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, size = { "(monitor_w*0.45)", "(monitor_h*0.45)" } })
  hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, center = true })
  hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
  hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, size = { "(monitor_w*0.45)", "(monitor_h*0.45)" } })
  hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, center = true })
  hl.window_rule({ match = { class = ".*plasmawindowed.*" }, float = true })
  hl.window_rule({ match = { class = "kcm_.*" }, float = true })
  hl.window_rule({ match = { class = ".*bluedevilwizard" }, float = true })
  hl.window_rule({ match = { title = ".*Welcome" }, float = true })
  hl.window_rule({ match = { title = ".*Preferences" }, float = true })
  hl.window_rule({ match = { title = ".*Shell conflicts.*" }, float = true })
  hl.window_rule({ match = { class = "org.freedesktop.impl.portal.desktop.kde" }, float = true })
  hl.window_rule({ match = { class = "org.freedesktop.impl.portal.desktop.kde" }, size = { "(monitor_w*0.60)", "(monitor_h*0.65)" } })

  --function is_plugin_loaded(name)
  --    for _,v in pairs(hl.get_loaded_plugins()) do
  --      if v.name == name then return true end
  --    end
  --    return false
  --end
  --
  --if is_plugin_loaded("imgborders") then
  --    hl.config({
  --      plugin = {
  --        imgborders = {
  --          image = "${border}",
  --          sizes = 7,7,7,7, -- top, right, bottom, left
  --          insets = 1,1,1,1, -- top, right, bottom, left
  --          scale = 1.2,
  --          smooth = false,
  --          blur = false,
  --        },
  --      },
  --    })
  --end
''

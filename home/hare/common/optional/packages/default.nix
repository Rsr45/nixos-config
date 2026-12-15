{
  pkgs,
  pkgsUnstable,
  config,
  lib,
  ...
}: {
  xresources.properties = {
    "*scrollBar" = true;
    "*scrollstyle" = "xterm";
    "*scrollbar*thumb" = builtins.toFile "t.xbm" ''
      #define t_width 1
      #define t_height 1
      static unsigned char t_bits[] = {
        0xff
      };
    '';
    "*scrollBarBorder" = 0;
    "*internalBorder" = 5;
    "xterm*scrollbar*background" = "${config.lib.stylix.colors.withHashtag.base05}";
    "xterm*scrollbar*foreground" = "${config.lib.stylix.colors.withHashtag.base00}";

    "xterm*font" = "${config.stylix.fonts.monospace.name}";
    "! xterm*faceSize" = "${toString config.stylix.fonts.sizes.terminal}";

    "st.font" = "${config.stylix.fonts.monospace.name}:size=${toString config.stylix.fonts.sizes.terminal}";
    "st.foreground" = "${config.lib.stylix.colors.withHashtag.base05}";
    "st.cursorColor" = "${config.lib.stylix.colors.withHashtag.base05}";
    "st.background" = "${config.lib.stylix.colors.withHashtag.base00}";

    "st.color0" = "${config.lib.stylix.colors.withHashtag.base00}";
    "st.color1" = "${config.lib.stylix.colors.withHashtag.base08}";
    "st.color2" = "${config.lib.stylix.colors.withHashtag.base0B}";
    "st.color3" = "${config.lib.stylix.colors.withHashtag.base0A}";
    "st.color4" = "${config.lib.stylix.colors.withHashtag.base0D}";
    "st.color5" = "${config.lib.stylix.colors.withHashtag.base0E}";
    "st.color6" = "${config.lib.stylix.colors.withHashtag.base0C}";
    "st.color7" = "${config.lib.stylix.colors.withHashtag.base05}";
    "st.color8" = "${config.lib.stylix.colors.withHashtag.base02}";
    "st.color9" = "${config.lib.stylix.colors.withHashtag.base08}";
    "st.color10" = "${config.lib.stylix.colors.withHashtag.base0B}";
    "st.color11" = "${config.lib.stylix.colors.withHashtag.base0A}";
    "st.color12" = "${config.lib.stylix.colors.withHashtag.base0D}";
    "st.color13" = "${config.lib.stylix.colors.withHashtag.base0E}";
    "st.color14" = "${config.lib.stylix.colors.withHashtag.base0C}";
    "st.color15" = "${config.lib.stylix.colors.withHashtag.base07}";
    "st.color16" = "${config.lib.stylix.colors.withHashtag.base09}";
    "st.color17" = "${config.lib.stylix.colors.withHashtag.base0F}";
    "st.color18" = "${config.lib.stylix.colors.withHashtag.base01}";
    "st.color19" = "${config.lib.stylix.colors.withHashtag.base02}";
    "st.color20" = "${config.lib.stylix.colors.withHashtag.base04}";
    "st.color21" = "${config.lib.stylix.colors.withHashtag.base06}";
  };

  programs = {
    vifm.enable = true;
    xplr = {
      enable = true;
      extraConfig = ''
        -- Plugins
        require("type-to-nav").setup()


        local kdeconnect_share = {
          help = "share via kdeconnect",
          messages = {
            {
              BashExecSilently0 = [===[
                set -u

                # Set to 1 to use desktop notifications instead of xplr log messages.
                notify=0

                note() {
                  if [ "$notify" -eq 1 ] && command -v notify-send >/dev/null 2>&1; then
                    notify-send -a "Kdeconnect" "$*"
                  elif [ -n "''${XPLR:-}" ]; then
                    "$XPLR" -m 'LogInfo: %q' "$*"
                  else
                    printf '[Kdeconnect] %s\n' "$*" >&2
                  fi
                }

                paths=()
                if [ -s "''${XPLR_PIPE_SELECTION_OUT:-}" ]; then
                  mapfile -d "" -t paths < "$XPLR_PIPE_SELECTION_OUT"
                elif [ -n "''${XPLR_FOCUS_PATH:-}" ]; then
                  paths=("$XPLR_FOCUS_PATH")
                fi

                if [ "''${#paths[@]}" -eq 0 ]; then
                  note "Nothing to send (no selection and no focused file)"
                  exit 1
                fi

                files=()
                for path in "''${paths[@]}"; do
                  if [ -f "$path" ]; then
                    files+=("$path")
                  else
                    note "Skipping (not a regular file): $path"
                  fi
                done

                if [ "''${#files[@]}" -eq 0 ]; then
                  note "No regular files to send"
                  exit 1
                fi

                mapfile -t devices < <(kdeconnect-cli --list-available --name-only 2>/dev/null)
                if [ "''${#devices[@]}" -eq 0 ]; then
                  note "No paired and available devices"
                  exit 1
                fi

                # Wayland uses bemenu, X11 uses dmenu.  Return 2 when no suitable
                # picker is available, 1 when the user cancels.
                pick_device() {
                  if [ -n "''${WAYLAND_DISPLAY:-}" ] || [ "''${XDG_SESSION_TYPE:-}" = "wayland" ]; then
                    if command -v bemenu >/dev/null 2>&1; then
                      printf '%s\n' "''${devices[@]}" | bemenu -p 'KDE Connect device'
                      return $?
                    fi
                    return 2
                  fi

                  if [ -n "''${DISPLAY:-}" ] || [ "''${XDG_SESSION_TYPE:-}" = "x11" ]; then
                    if command -v dmenu >/dev/null 2>&1; then
                      printf '%s\n' "''${devices[@]}" | dmenu -p 'KDE Connect device'
                      return $?
                    fi
                    return 2
                  fi

                  if command -v bemenu >/dev/null 2>&1; then
                    printf '%s\n' "''${devices[@]}" | bemenu -p 'KDE Connect device'
                    return $?
                  elif command -v dmenu >/dev/null 2>&1; then
                    printf '%s\n' "''${devices[@]}" | dmenu -p 'KDE Connect device'
                    return $?
                  fi

                  return 2
                }

                if [ "''${#devices[@]}" -eq 1 ]; then
                  device="''${devices[0]}"
                else
                  picked=$(pick_device)
                  picker_status=$?
                  if [ "$picker_status" -eq 2 ]; then
                    device="''${devices[0]}"
                    note "No menu picker found; using $device"
                  elif [ "$picker_status" -ne 0 ] || [ -z "$picked" ]; then
                    note "No KDE Connect device selected"
                    exit 1
                  else
                    device="$picked"
                  fi
                fi

                failed=0
                for file in "''${files[@]}"; do
                  if ! kdeconnect-cli --name "$device" --share "$file"; then
                    failed=1
                  fi
                done

                if [ "$failed" -eq 0 ]; then
                  note "Sent ''${#files[@]} file(s) to $device"
                  "$XPLR" -m 'ClearSelection'
                else
                  note "Some files could not be sent to $device"
                fi
              ]===],
            },
          },
        }

        -- Wrap an action so it returns to default mode after its messages finish.
        -- Use this for keys in the temporary ; mode, the way nnn plugin shortcuts
        -- return to normal mode.
        local function returning_to_default(action)
          local messages = {}
          for _, message in ipairs(action.messages) do
            messages[#messages + 1] = message
          end
          messages[#messages + 1] = "PopMode"
          messages[#messages + 1] = { SwitchModeBuiltin = "default" }
          return {
            help = action.help,
            messages = messages,
          }
        end

        -- Optional ;s shortcut via a dedicated custom mode.  Each key performs its
        -- action and returns to default mode, like nnn's plugin shortcuts.  Add more
        -- keys with returning_to_default(...), for example:
        --   n = returning_to_default(some_other_action),
        xplr.config.modes.custom.plugins = {
          name = "plugins",
          key_bindings = {
            on_key = {
              enter = {
                help = "default mode",
                messages = {
                  "PopMode",
                  { SwitchModeBuiltin = "default" },
                },
              },
              s = returning_to_default(kdeconnect_share),
            },
          },
        }

        xplr.config.modes.builtin.default.key_bindings.on_key[";"] = {
          help = "plugins",
          messages = {
            { SwitchModeCustom = "plugins" },
          },
        }

        -- keybinds
        xplr.config.modes.builtin.default.key_bindings.on_key['*'] = {
          help = 'toggle exe',
          messages = {
            {
              BashExecSilently0 = [===[
                  f="$XPLR_FOCUS_PATH"
                  if [ -x "$f" ]; then chmod -x "$f"; else chmod +x "$f"; fi
                  "$XPLR" -m 'ExplorePwd'
                  "$XPLR" -m 'FocusPath: %q' "$f"
                ]===],
            },
          },
        }

        xplr.config.modes.builtin.default.key_bindings.on_key.R = {
          help = "batch rename",
          messages = {
            {
              BashExec = [===[
               SELECTION=$(cat "''${XPLR_PIPE_SELECTION_OUT:?}")
               NODES=''${SELECTION:-$(cat "''${XPLR_PIPE_DIRECTORY_NODES_OUT:?}")}
               if [ "$NODES" ]; then
                 echo -e "$NODES" | renamer
                 "$XPLR" -m ExplorePwdAsync
               fi
             ]===],
            },
          },
        }


        -- This is a Lua-pattern port of the font-lock matchers used by
        -- `denote-dired-mode' in denote.el (4.3.1):
        --
        --   denote-faces-directory-matcher
        --   date identifier regexp
        --   denote-faces-identifier-matcher
        --   denote-faces-title-matcher
        --   denote-faces-keywords-matcher
        --   denote-faces-signature-matcher
        --   delimiter regexp
        --   extension regexp
        --
        -- Lua patterns have no `\|` alternation, so every Emacs alternation branch
        -- becomes a separate Lua pattern in the `patterns` list.  The engine picks
        -- the branch whose delimiter comes first, which is what the non-greedy
        -- `[^/]*?` in the Emacs regexes does.
        --
        -- Font-lock in Denote applies faces without overriding earlier matches, so
        -- this engine also uses first-match-wins.

        -- Approximate the Denote faces with xplr colors.  Change these freely.
        local colors = {
            directory = "LightCyan",  -- denote-faces-subdirectory (bold)
            date = "LightBlue",       -- denote-faces-date / -year / -month / -day / -time
            title = "White",          -- denote-faces-title
            keywords = "LightGreen",  -- denote-faces-keywords
            signature = "Yellow",     -- denote-faces-signature
            delimiter = "DarkGray",   -- denote-faces-delimiter + -time-delimiter
            extension = "DarkGray",   -- denote-faces-extension
        }

        -- Emacs regexp: \\(?1:.*/\\)[^/]*$
        -- Lua: (.*/)[^/]*$
        -- Not used for the basename column, but kept for completeness.
        local directory_rule = {
            name = "directory",
            pattern = "(.*/)[^/]*$",
            capture = 1,
            color = "directory",
        }

        -- Emacs regexp:
        -- \\(?1:[0-9]\\{4\\}\\)\\(?2:[0-9]\\{2\\}\\)\\(?3:[0-9]\\{2\\}\\)
        -- \\(?7:T\\)\\(?4:[0-9]\\{2\\}\\)\\(?5:[0-9]\\{2\\}\\)\\(?6:[0-9]\\{2\\}\\)
        --
        -- Lua:
        -- (%d%d%d%d)(%d%d)(%d%d)(T)(%d%d)(%d%d)(%d%d)
        --
        -- Lua captures are numbered in opening-parenthesis order:
        -- 1=year 2=month 3=day 4=T 5=hour 6=minute 7=second.
        local date_rule = {
            name = "date-identifier",
            pattern = "(%d%d%d%d)(%d%d)(%d%d)(T)(%d%d)(%d%d)(%d%d)",
            parts = {
                { 1, "date" },
                { 2, "date" },
                { 3, "date" },
                { 4, "delimiter" }, -- the T in 20240519T073456
                { 5, "date" },
                { 6, "date" },
                { 7, "date" },
            },
        }

        -- Emacs regexp:
        -- @@\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*$
        -- @@\\(?1:[^/]*\\)$
        --
        -- Lua branches, one per Emacs alternative:
        local identifier_rule = {
            name = "identifier",
            patterns = {
                "@@()[^/]-()@@[^/]*$",
                "@@()[^/]-()%-%-[^/]*$",
                "@@()[^/]-()__[^/]*$",
                "@@()[^/]-()==[^/]*$",
                "@@()[^/]-()%.[^/]*$",
                "@@()[^/]*()$",
            },
            span = true,
            color = "date",
        }

        -- Emacs regexp:
        -- --\\(?1:[^/]*?\\)\\(@@\\|__\\|==\\|\\.\\)[^/]*$
        -- --\\(?1:[^/]*\\)$
        local title_rule = {
            name = "title",
            patterns = {
                "%-%-()[^/]-()@@[^/]*$",
                "%-%-()[^/]-()__[^/]*$",
                "%-%-()[^/]-()==[^/]*$",
                "%-%-()[^/]-()%.[^/]*$",
                "%-%-()[^/]*()$",
            },
            span = true,
            color = "title",
        }

        -- Emacs regexp:
        -- __\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*$
        -- __\\(?1:[^/]*\\)$
        local keywords_rule = {
            name = "keywords",
            patterns = {
                "__()[^/]-()@@[^/]*$",
                "__()[^/]-()%-%-[^/]*$",
                "__()[^/]-()__[^/]*$",
                "__()[^/]-()==[^/]*$",
                "__()[^/]-()%.[^/]*$",
                "__()[^/]*()$",
            },
            span = true,
            color = "keywords",
        }

        -- Emacs regexp:
        -- ==\\(?1:[^/]*?\\)\\(@@\\|--\\|__\\|==\\|\\.\\)[^/]*$
        -- ==\\(?1:[^/]*\\)$
        local signature_rule = {
            name = "signature",
            patterns = {
                "==()[^/]-()@@[^/]*$",
                "==()[^/]-()%-%-[^/]*$",
                "==()[^/]-()__[^/]*$",
                "==()[^/]-()==[^/]*$",
                "==()[^/]-()%.[^/]*$",
                "==()[^/]*()$",
            },
            span = true,
            color = "signature",
        }

        -- Emacs regexp: \\(@@\\|--\\|__\\|==\\)
        local delimiter_rule = {
            name = "delimiters",
            patterns = { "@@", "%-%-", "__", "==" },
            color = "delimiter",
        }

        -- Emacs regexp: \\..*$
        local extension_rule = {
            name = "extension",
            pattern = "%..*$",
            color = "extension",
        }

        local rules = {
            directory_rule,
            date_rule,
            identifier_rule,
            title_rule,
            keywords_rule,
            signature_rule,
            delimiter_rule,
            extension_rule,
        }

        local function resolve_color(name)
            return colors[name] or name
        end

        local function apply_paint(styles, painted, from, to, style)
            if not from or not to or from > to then
                return
            end

            for i = from, to do
                if not painted[i] then
                    styles[i] = style
                    painted[i] = true
                end
            end
        end

        -- Locate string captures inside a match.  Denote's date regexp has seven
        -- ordinary captures; this maps each capture to a byte range.
        local function capture_ranges(text, match_start, captures)
            local ranges = {}
            local search_from = match_start

            for index, value in ipairs(captures) do
                if type(value) == "string" then
                    local from, to = text:find(value, search_from, true)

                    if from then
                        ranges[index] = { from, to }
                        search_from = to + 1
                    end
                end
            end

            return ranges
        end

        -- A rule with `patterns` and `span = true` has two position captures:
        -- () before the content and () after it.  Choose the branch whose content
        -- ends first, mirroring the non-greedy `[^/]*?` with alternation.
        local function apply_span_rule(text, rule, styles, painted, style)
            local init = 1

            while init <= #text do
                local best = nil

                for _, pattern in ipairs(rule.patterns) do
                    local s, e, content_start, content_end = text:find(pattern, init)

                    if s and type(content_start) == "number" and type(content_end) == "number" then
                        if not best
                            or s < best.s
                            or (s == best.s and content_end < best.content_end)
                        then
                            best = {
                                s = s,
                                e = e,
                                content_start = content_start,
                                content_end = content_end,
                            }
                        end
                    end
                end

                if not best then
                    break
                end

                -- The second empty capture () points at the delimiter, so the
                -- content itself ends one byte earlier.
                apply_paint(styles, painted, best.content_start, best.content_end - 1, style)
                init = best.e + 1

                -- Safety for an empty whole match.
                if init <= best.s then
                    init = best.s + 1
                end
            end
        end

        local function apply_parts_rule(text, rule, styles, painted, style_by_name)
            local init = 1

            while init <= #text do
                local found = { text:find(rule.pattern, init) }
                local s = found[1]
                local e = found[2]

                if not s then
                    break
                end

                local captures = {}
                for i = 3, #found do
                    captures[#captures + 1] = found[i]
                end

                local ranges = capture_ranges(text, s, captures)

                for _, part in ipairs(rule.parts) do
                    local range = ranges[part[1]]
                    local style = style_by_name(part[2])

                    if range then
                        apply_paint(styles, painted, range[1], range[2], style)
                    end
                end

                init = e + 1

                if init <= s then
                    init = s + 1
                end
            end
        end

        local function apply_whole_rule(text, rule, styles, painted, style)
            local init = 1

            while init <= #text do
                local s, e = text:find(rule.pattern, init)

                if not s then
                    break
                end

                apply_paint(styles, painted, s, e, style)
                init = e + 1

                if init <= s then
                    init = s + 1
                end
            end
        end

        local function apply_capture_rule(text, rule, styles, painted, style)
            local init = 1

            while init <= #text do
                local found = { text:find(rule.pattern, init) }
                local s = found[1]
                local e = found[2]
                local capture_start = found[3]
                local capture_end = found[4]

                if not s then
                    break
                end

                if type(capture_start) == "number" and type(capture_end) == "number" then
                    apply_paint(styles, painted, capture_start, capture_end, style)
                elseif type(capture_start) == "string" then
                    local from, to = text:find(capture_start, s, true)
                    apply_paint(styles, painted, from, to, style)
                else
                    apply_paint(styles, painted, s, e, style)
                end

                init = e + 1

                if init <= s then
                    init = s + 1
                end
            end
        end

        local function render_name(text, base_style)
            local styles = {}
            local painted = {}
            local style_cache = {}

            for i = 1, #text do
                styles[i] = base_style
            end

            local function style_by_name(name)
                local resolved = resolve_color(name)

                if not resolved then
                    return base_style
                end

                if not style_cache[resolved] then
                    style_cache[resolved] = xplr.util.style_mix({
                        base_style,
                        { fg = resolved },
                    })
                end

                return style_cache[resolved]
            end

            for _, rule in ipairs(rules) do
                local style = style_by_name(rule.color)

                if rule.parts then
                    apply_parts_rule(text, rule, styles, painted, style_by_name)
                elseif rule.patterns and rule.span then
                    apply_span_rule(text, rule, styles, painted, style)
                elseif rule.patterns then
                    for _, pattern in ipairs(rule.patterns) do
                        apply_whole_rule(text, { pattern = pattern }, styles, painted, style)
                    end
                elseif rule.capture then
                    apply_capture_rule(text, rule, styles, painted, style)
                elseif rule.pattern then
                    apply_whole_rule(text, rule, styles, painted, style)
                end
            end

            local parts = {}
            local run_start = 1
            local run_style = styles[1]

            for i = 2, #text + 1 do
                if i > #text or styles[i] ~= run_style then
                    parts[#parts + 1] = xplr.util.paint(
                        text:sub(run_start, i - 1),
                        run_style
                    )
                    run_start = i
                    run_style = styles[i]
                end
            end

            return table.concat(parts)
        end

        xplr.fn.custom.fmt_denote_filename = function(m)
            local base_style = xplr.util.style_mix({
                xplr.util.lscolor(m.absolute_path),
                m.style or {},
            })

            local rendered = (m.tree or "") .. (m.prefix or "")

            if m.meta and m.meta.icon then
                rendered = rendered .. m.meta.icon .. " "
            end

            rendered = rendered .. render_name(m.relative_path, base_style)

            if m.is_dir then
                rendered = rendered .. xplr.util.paint("/", base_style)
            end

            rendered = rendered .. (m.suffix or "") .. " "

            return rendered
        end

        -- Column 1 is the index column, column 2 is the file-name column.
        xplr.config.general.table.row.cols[2].format = "custom.fmt_denote_filename"

      '';

      #   ''
      #
      #   require("wl-clipboard").setup {
      #     copy_command = "wl-copy -t text/uri-list",
      #     paste_command = "wl-paste",
      #     keep_selection = true,
      #   }
      # '';
      plugins = {
        # wl-clipboard = pkgs.fetchFromGitHub {
        #   owner = "sayanarijit";
        #   repo = "wl-clipboard.xplr";
        #   rev = "a3ffc87460c5c7f560bffea689487ae14b36d9c3";
        #   hash = "sha256-I4rh5Zks9hiXozBiPDuRdHwW5I7ppzEpQNtirY0Lcks=";
        # };
        type-to-nav = pkgs.fetchFromGitHub {
          owner = "sayanarijit";
          repo = "type-to-nav.xplr";
          rev = "de817bd19c56b7cbb1c39c05e4412b7f188b548c";
          hash = "sha256-BBIGX0gLJeX3F0wn22IGUr/qzlL4ryh0RjsZURJ1xq4=";
        };
        # local-plugin = "/home/user/.config/plugins/local-plugin";
      };
    };
    nnn.enable = true;
    lf = {
      enable = true;
      extraConfig = ''
        set previewer ~/.config/lf/previewer
        set cleaner ~/.config/lf/cleaner
        set ifs "\n"
        set info custom

        cmd z %{{
            result="$(zoxide query --exclude "$PWD" "$@" | sed 's/\\/\\\\/g;s/"/\\"/g')"
            lf -remote "send $id cd \"$result\""
        }}

        cmd zi ''${{
            result="$(zoxide query -i | sed 's/\\/\\\\/g;s/"/\\"/g')"
            lf -remote "send $id cd \"$result\""
        }}

        cmd on-cd &{{
            zoxide add "$PWD"
        }}

        cmd on-load &{{
            cd "$(dirname "$1")" || exit 1
            [ "$(git rev-parse --is-inside-git-dir 2>/dev/null)" = false ] || exit 0

            cmds=""

            for file in "$@"; do
                case "$file" in
                    */.git|*/.git/*) continue;;
                esac

                status=$(git status --porcelain --ignored -- "$file" | cut -c1-2 | head -n1)

                if [ -n "$status" ]; then
                    cmds="''${cmds}addcustominfo ''${file} \"$status\"; "
                else
                    cmds="''${cmds}addcustominfo ''${file} '''; "
                fi
            done

            lf -remote "send $id :$cmds"
        }}

        cmd brename ''${{
            [ -n "$fs" ] && edir -- $fs || edir
        }}

        cmd remove ''${{
            if [ -z $fs ]; then
                rm -fr $f
            else
                IFS=':'; echo $fs | tr " " "\n"
                echo 'delete? [y/n]'
                read ans

                [ $ans = 'y' ] && (echo 'deleting files...' && rm -fr $fs) || (echo 'cancelled...')
            fi
        }}

        cmd fzf_search ''${{
            cmd="rg --column --line-number --no-heading --color=always --smart-case"
            fzf --ansi --disabled --layout=reverse --header="Search in files" --delimiter=: \
                --bind="start:reload([ -n {q} ] && $cmd -- {q} || true)" \
                --bind="change:reload([ -n {q} ] && $cmd -- {q} || true)" \
                --bind='enter:become(lf -remote "send $id select \"$(printf "%s" {1} | sed '\'''s/\\/\\\\/g;s/"/\\"/g'\''')\"")' \
                --preview='cat -- {1}' # Use your favorite previewer here (bat, source-highlight, etc.), for example:
                #--preview-window='+{2}-/2' \
                #--preview='bat --color=always --highlight-line={2} -- {1}'
                # Alternatively you can even use the same previewer you've configured for lf
                #--preview='~/.config/lf/cleaner; ~/.config/lf/previewer {1} "$FZF_PREVIEW_COLUMNS" "$FZF_PREVIEW_LINES" "$FZF_PREVIEW_LEFT" "$FZF_PREVIEW_TOP"'
        }}

        cmd extract ''${{
            set -f
            ouch decompress $fx
        }}

        cmd on-cd &{{
            # display repository status in your prompt
            if [ -d .git ] || [ -f .git ]; then
                branch="$(git branch --show-current 2>/dev/null)" || true
                remote="$(git config --get "branch.$branch.remote" 2>/dev/null)" || true
                url="$(git remote get-url "$remote" 2>/dev/null)" || true
                fmt="\033[32;1m%u@%h\033[0m:\033[34;1m%w\033[0m\033[33;1m [GIT BRANCH:> $branch >> $url]\033[0m"
            elif [ -d .hg ]; then
                hg="$(hg branch 2>/dev/null)" || true
                fmt="\033[32;1m%u@%h\033[0m:\033[34;1m%w\033[0m\033[33;1m [HG BRANCH:> $hg]\033[0m"
            elif [ -d .svn ]; then
                svn="$(svn info 2>/dev/null | awk '/^URL: /{print $2}')" || true
                fmt="\033[32;1m%u@%h\033[0m:\033[34;1m%w\033[0m\033[33;1m [SVN URL:> $svn]\033[0m"
            else
                fmt="\033[32;1m%u@%h\033[0m:\033[34;1m%d\033[0m\033[1m%f\033[0m"
            fi
            lf -remote "send $id set promptfmt \"$fmt\""
        }}

        cmd trash %trash $fx
        cmd total-file-size  %du -sh $fx | fzf

        map *n push :total-file-size<space>

        map d
        map dd delete
        map dD trash

        map \;
        map \;c push :z<space>

        map R brename

        map gs :fzf_search
      '';
    };
    ripgrep = {
      enable = true;
      arguments = [
        "--max-columns=469"
        "--max-columns-preview"
        "--smart-case"
        "--column"
        "--no-ignore"

        "--colors=line:style:intense"
        "--colors=line:fg:172"
        "--colors=column:fg:136"
        "--colors=match:fg:202"
        "--colors=match:style:bold"
        "--colors=path:style:intense"
        "--colors=path:fg:142"
        "--colors=path:style:underline"

        ## types

        # web
        "--type-add"
        "web:*.{html,css,php,phtml,md,js}*"

        # text
        "--type-add"
        "text:*.{txt,text,md}*"

        # ignore

        "--glob=!.cache/*"
        "--glob=!SteamLibrary/*"
        "--glob=!.steampath/*"
        "--glob=!.steampid/*"
        "--glob=!.wine/*"
        "--glob=!wineprefixes/*"
        "--glob=!Steam/*"
        "--glob=!.steam/*"

        # maybes

        "--glob=!.cargo/*"
        "--glob=!.gradle/*"
        "--glob=!.PlayOnLinux/*"
      ];
    };
    ripgrep-all.enable = true;
    fd.enable = true;
    fzf = {
      enable = true;
      enableFishIntegration = true;
    };
  };

  programs.lutris = {
    enable = true;
    defaultWinePackage = pkgs.proton-ge-bin;
    protonPackages = with pkgs; [proton-ge-bin];
    extraPackages = with pkgs; [
      mangohud
      winetricks
      gamescope
      gamemode
      umu-launcher
    ];
  };

  xdg.configFile = {
    "retroarch/system/scph5500.bin".source = lib.custom.relativeToRoot "shared/bios/ps1/scph5500.bin";
    "retroarch/system/scph5501.bin".source = lib.custom.relativeToRoot "shared/bios/ps1/scph5501.bin";
    "retroarch/system/scph5502.bin".source = lib.custom.relativeToRoot "shared/bios/ps1/scph5502.bin";
    "retroarch/system/psxonpsp660.bin".source =
      lib.custom.relativeToRoot "shared/bios/ps1/psxonpsp660.bin";
    "retroarch/system/ps1_rom.bin".source = lib.custom.relativeToRoot "shared/bios/ps1/ps1_rom.bin";
    "PCSX2/bios/ps2-0230a".source = lib.custom.relativeToRoot "shared/bios/ps2/ps2-0230a-20080220.bin";
    "PCSX2/bios/ps2-0230e".source = lib.custom.relativeToRoot "shared/bios/ps2/ps2-0230e-20080220.bin";
    "PCSX2/bios/ps2-0220h".source = lib.custom.relativeToRoot "shared/bios/ps2/ps2-0220h-20060210.bin";
    "PCSX2/bios/ps2-0210j".source = lib.custom.relativeToRoot "shared/bios/ps2/ps2-0210j-20040917.bin";

    "PCSX2/memcards".source =
      config.lib.file.mkOutOfStoreSymlink "${config.xdg.userDirs.extraConfig.GAMES}/ps2/memcards";
    "PCSX2/covers".source =
      config.lib.file.mkOutOfStoreSymlink "${config.xdg.userDirs.extraConfig.GAMES}/ps2/covers";
    "PCSX2/sstates".source =
      config.lib.file.mkOutOfStoreSymlink "${config.xdg.userDirs.extraConfig.GAMES}/ps2/sstates";
  };

  programs.retroarch = {
    enable = true;
    cores = {
      mgba.enable = true;
      snes9x = {
        enable = true;
        package = pkgs.libretro.snes9x2010;
      };
      swanstation.enable = true;
      beetle-psx-hw.enable = true;
      beetle-psx.enable = true;
      flycast.enable = true;
    };
    settings = {
      menu_driver = "xmb";
      savestate_auto_index = "true";
      sort_savefiles_by_content_enable = "true";
      sort_savefiles_enable = "true";
      sort_savestates_by_content_enable = "true";
      sort_savestates_enable = "true";
      savefiles_in_content_dir = "true";
      savestates_in_content_dir = "true";
      screenshots_in_content_dir = "true";
      # systemfiles_in_content_dir = "false"; # doub that will be good
    };
  };

  programs.prismlauncher = {
    enable = false;
  };

  services.kdeconnect.enable = true;

  programs = {
    # vicinae = {
    #   enable = true;
    #   # systemd.enable = false;
    #   settings = {
    #     "launcher_window" = {
    #       rounding = 0;
    #       "client_side_decorations" = {
    #         # "enabled": true,
    #         # // @Deprecated: prefer the top-level launcher_window.rounding.
    #         # // "rounding": 10,
    #         "border_width" = 2;
    #         #
    #         # // Draws drop shadows on the client side, ONLY if we are a layer surface.
    #         # // We assume that non layer surfaces may already have drop shadows drawn by the compositor.
    #         # // In order to play well with blur, we do NOT allow drop shadows if the compositor doesn't support
    #         # // the ext-background-effect protocol (which allows defining a specific region to blur).
    #         # # "shadow_size": 12
    #       };
    #     };
    #
    #     "close_on_focus_loss" = true;
    #     "keybinding" = "emacs";
    #     "input_server" = {
    #       "enabled" = false;
    #     };
    #     "font" = {
    #       "rendering" = "native";
    #     };
    #     "providers" = {
    #       "applications" = {
    #         "preferences" = {
    #           "defaultAction" = "launch";
    #           # launchPrefix = "runapp";
    #         };
    #       };
    #       "clipboard" = {
    #         "enabled" = false;
    #         "preferences" = {
    #           # "encryption" = true;
    #           "eraseOnStartup" = true;
    #           "ignorePasswords" = false;
    #           "monitoring" = false;
    #         };
    #       };
    #       "developer" = {
    #         "enabled" = false;
    #       };
    #       "manage-shortcuts" = {
    #         "enabled" = false;
    #       };
    #       "raycast-compat" = {
    #         "enabled" = false;
    #       };
    #       "snippets" = {
    #         "enabled" = false;
    #       };
    #       "theme" = {
    #         "enabled" = false;
    #       };
    #     };
    #   };
    # };
  };
  programs.gpg.enable = true;
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };

  programs.neovide.enable = true;

  programs.opencode.enable = true;
}

{pkgs, ...}: {
  home.packages = with pkgs; [
    (writeShellApplication {
      name = "tmux-sessionizer";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        findutils
        procps
        tmux
        coreutils
      ];
      text = ''
        if [[ $# -eq 1 ]]; then
            selected=$1
        else
            selected=$(find ~/Dev ~/Projects ~/ ~/Personal -mindepth 1 -maxdepth 1 -type d | fzf)
        fi

        if [[ -z $selected ]]; then
            exit 0
        fi

        selected_name=$(basename "$selected" | tr . _)
        tmux_running=$(pgrep tmux)

        if [[ -z $TMUX ]] && [[ -z $tmux_running ]]; then
            tmux new-session -s "$selected_name" -c "$selected"
            exit 0
        fi

        if ! tmux has-session -t="$selected_name" 2> /dev/null; then
            tmux new-session -ds "$selected_name" -c "$selected"
        fi

        tmux switch-client -t "$selected_name"
      '';
    })
  ];
  programs.tmux = {
    enable = true;
    clock24 = true;
    mouse = true;
    baseIndex = 1;
    keyMode = "vi";
    # prefix = "C-a";
    shortcut = "a";
    terminal = "screen-256color";
    shell = "${pkgs.zsh}/bin/zsh";
    extraConfig = ''
      unbind-key t
      bind t display-popup -E "exec tmux-sessionizer"

      bind r source-file ~/.config/tmux/tmux.conf \; display "Config reloaded!"
      bind Enter copy-mode

      unbind s
      unbind v
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"

      set-option -g status-position top
    '';
    # set -g status-interval 60
    #       WEATHER='#(curl -s wttr.in/Menemen\?format\="%%l:+%%c%%20%%t%%60%%w&period=60")'
    #       set -g status-right "$WEATHER ... %H:%M %d-%m-%Y"

    plugins = let
      tmux-navigate = pkgs.tmuxPlugins.mkTmuxPlugin {
        pluginName = "tmux-navigate";
        version = "20221011";
        src = pkgs.fetchFromGitHub {
          owner = "sunaku";
          repo = "tmux-navigate";
          rev = "27c83cd229bceff55e6318cce7945995623a6106";
          hash = "sha256-Rn/rIbFx2zCyzvLZmbf7q1nF97Yi9dONUDv1QDcscxo=";
        };
      };
    in
      with pkgs; [
        tmuxPlugins.cpu
        {
          plugin = tmuxPlugins.resurrect;
          extraConfig = "set -g @resurrect-strategy-nvim 'session'";
        }
        {
          plugin = tmuxPlugins.continuum;
          extraConfig = ''
            set -g @continuum-restore 'on'
            set -g @continuum-save-interval '60' # minutes
          '';
        }
        # {
        #   plugin = tmuxPlugins.vim-tmux-navigator;
        #   extraConfig = ''
        #     set -g @vim_navigator_mapping_left "C-S-t"
        #     set -g @vim_navigator_mapping_right "C-S-d"
        #     set -g @vim_navigator_mapping_up "C-S-l"
        #     set -g @vim_navigator_mapping_down "C-S-r"
        #     set -g @vim_navigator_mapping_prev ""  # removes the C-\ binding
        #     set -g @vim_navigator_prefix_mapping_clear_screen "" # disable the automatic mapping of <prefix> C-l to send C-l
        #   '';
        # }
        {
          plugin = tmux-navigate;
          extraConfig = ''
            set -g @navigate-back  "-n M-m"
            set -g @navigate-left  "-n M-t"
            set -g @navigate-up    "-n M-l"
            set -g @navigate-down  "-n M-r"
            set -g @navigate-right "-n M-d"
          '';
        }
      ];
  };
}

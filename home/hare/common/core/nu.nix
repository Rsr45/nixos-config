{config, ...}: {
  programs = {
    carapace = {
      enable = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
    };

    starship = {
      enableNushellIntegration = false;
    };

    eza = {
      enableNushellIntegration = true;
    };

    zoxide = {
      enableNushellIntegration = true;
    };
  };

  programs.nushell = {
    enable = true;
    loadSessionVariables = true;

    settings = {
      show_banner = false;
      buffer_editor = "nvim";
      abbreviations = config.home.shellAliases;
    };

    envFile.text = ''
      $env.CARAPACE_BRIDGES = 'fish,inshellisense'
    '';
    # $env.TRANSIENT_PROMPT_COMMAND = ^starship module character

    configFile.text = ''
      # General ================================================================
      $env.config.show_banner = false
      $env.config.bracketed_paste = true

      # Table view
      $env.config.table.mode = 'compact_double'
      $env.config.table.header_on_separator = true
      $env.config.table.missing_value_symbol = '×'
      $env.config.table.trim = { methodology: "truncating", truncating_suffix: "…" }

      $env.config.datetime_format.table = "%Y.%m.%d %H:%M:%S"
      $env.config.datetime_format.normal = "%Y.%m.%d %H:%M:%S"

      $env.config.completions.algorithm = "fuzzy"

      # Vi mode ================================================================
      $env.config.edit_mode = 'vi'
      $env.config.cursor_shape.vi_insert = 'line'
      $env.config.cursor_shape.vi_normal = 'block'

      # Run nnn with dynamic changing directory to the environment.
      #
      # $env.XDG_CONFIG_HOME sets the home folder for `nnn` folder and its $env.NNN_TMPFILE variable.
      # See manual NNN(1) for more information.
      #
      # Import module using `use quitcd.nu n` to have `n` command in your context.
      export def --env n [
      ...args : string # Extra flags to launch nnn with.
      --selective = false # Change directory only when exiting via ^G.
      ]: nothing -> nothing {

      # The behaviour is set to cd on quit (nnn checks if $env.NNN_TMPFILE is set).
      # Hard-coded to its respective behaviour in `nnn` source-code.
      let nnn_tmpfile = $env
      	| default '~/.config/' 'XDG_CONFIG_HOME'
      	| get 'XDG_CONFIG_HOME'
      	| path join 'nnn/.lastd'
      	| path expand

      # Launch nnn. Add desired flags after `^nnn`, ex: `^nnn -eda ...$args`,
      # or make an alias `alias n = n -eda`.
      if $selective {
      	^nnn ...$args
      } else {
      	NNN_TMPFILE=$nnn_tmpfile ^nnn ...$args
      }

      if ($nnn_tmpfile | path exists) {
      	# Remove <cd '> from the first part of the string and the last single quote <'>.
      	# Fix post-processing of nnn's given path that escapes its single quotes with POSIX syntax.
      	let path = open $nnn_tmpfile
      		| str replace --all --regex `^cd '|'$` ``
      		| str replace --all `'\''''` `'`

      	^rm -- $nnn_tmpfile

      	cd $path
      }
      }

      # Change working dir in shell to last dir in lf on exit (adapted from ranger).
      #
      # You need to add this to your Nushell Environment Config File
      # (Execute 'config env' in the nushell to open it).

      # For nushell version >= 0.87.0
      def --env --wrapped lfcd [...args: string] {
        cd (lf -print-last-dir ...$args)
      }
    '';
  };
}

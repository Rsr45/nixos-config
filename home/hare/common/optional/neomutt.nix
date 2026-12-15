{pkgs, ...}: {
  xdg.configFile."neomutt/mailcap".text = ''
    text/html; w3m -dump -T text/html %s; copiousoutput
  '';
  # text/html; lynx -assume_charset=%{charset} -display_charset=utf-8 -dump %s; nametemplate=%s.html; copiousoutput
  programs.notmuch.enable = true;
  programs.neomutt.enable = true;
  programs.neomutt.sort = "reverse-date";
  programs.neomutt.extraConfig = ''
    # Message index: navigate emails
    bind index <Up>   previous-entry
    bind index <Down> next-entry

    # Message viewer: scroll email
    bind pager <Up>   previous-line
    bind pager <Down> next-line

    # Navigate pages
    bind index <PageUp>   previous-page
    bind index <PageDown> next-page
    bind pager <PageUp>   previous-page
    bind pager <PageDown> next-page

    # Jump to beginning/end
    bind index <Home> first-entry
    bind index <End>  last-entry
    bind pager <Home> top
    bind pager <End>  bottom

    set record = "+[Gmail]/Sent Mail"
    set postponed = "+[Gmail]/Drafts"
    set trash = "+[Gmail]/Trash"

    # GPG Encryption
    set crypt_use_gpgme=yes
    set postpone_encrypt = yes
    set pgp_self_encrypt = yes
    set crypt_use_pka = no
    set crypt_autosign = no
    set crypt_autoencrypt = yes
    set crypt_autopgp = yes
    # Settings
    set reverse_name

    auto_view text/html
    set mailcap_path = ~/.config/neomutt/mailcap

    set date_format="%H:%M %d.%m.%y"
    set query_command = "${pkgs.notmuch}/bin/notmuch address --format=json --output=recipients '%s'"

    bind index,pager a noop
    macro index,pager a1 '<sync-mailbox><enter-command>source ~/.config/neomutt/efe54676@gmail.com<enter><change-folder>!<enter>;<check-stats>' "switch to efe54676@gmail.com"
    macro index,pager a2 '<sync-mailbox><enter-command>source ~/.config/neomutt/efe45676@gmail.com<enter><change-folder>!<enter>;<check-stats>' "switch to efe45676@gmail.com"
    macro index,pager a3 '<sync-mailbox><enter-command>source ~/.config/neomutt/muh1ttinefe@yandex.com<enter><change-folder>!<enter>;<check-stats>' "switch to muh1ttinefe@yandex.com"

    macro index S "<shell-escape>mbsync -V efe54676@gmail.com<enter><shell-escape>notmuch new<enter>" "sync email"
    macro index \Cf "<enter-command>unset wait_key<enter><shell-escape>read -p 'Enter a search term to find with notmuch: ' x; echo \$x >~/.cache/mutt_terms<enter><limit>~i \"\`notmuch search --output=messages \$(cat ~/.cache/mutt_terms) | head -n 600 | perl -le '@a=<>;s/\^id:// for@a;$,=\"|\";print@a' | perl -le '@a=<>; chomp@a; s/\\+/\\\\+/ for@a;print@a' \`\"<enter>" "show only messages matching a notmuch pattern"


    # Default index colors:
    color index yellow default '.*'
    color index_author red default '.*'
    color index_number white default
    color index_subject cyan default '.*'

    # New mail is boldened:
    color index brightyellow black "~N"
    color index_author brightred black "~N"
    color index_subject brightcyan black "~N"

    # Tagged mail is highlighted:
    color index brightyellow blue "~T"
    color index_author brightred blue "~T"
    color index_subject brightcyan blue "~T"

    # Flagged mail is highlighted:
    color index brightgreen default "~F"
    color index_subject brightgreen default "~F"
    color index_author brightgreen default "~F"

    # Other colors and aesthetic settings:
    mono bold bold
    mono underline underline
    mono indicator reverse
    mono error bold
    color normal default default
    color indicator brightblack white
    color sidebar_highlight red default
    color sidebar_divider brightblack black
    color sidebar_flagged red black
    color sidebar_new green black
    color error red default
    color tilde black default
    color message cyan default
    color markers red white
    color attachment white default
    color search brightmagenta default
    color status default black
    color hdrdefault brightgreen default
    color quoted green default
    color quoted1 blue default
    color quoted2 cyan default
    color quoted3 yellow default
    color quoted4 red default
    color quoted5 brightred default
    color signature brightgreen default
    color bold black default
    color underline black default

    # Regex highlighting:
    color header brightmagenta default "^From"
    color header brightcyan default "^Subject"
    color header brightwhite default "^(CC|BCC)"
    color header blue default ".*"
    color body brightred default "[\-\.+_a-zA-Z0-9]+@[\-\.a-zA-Z0-9]+" # Email addresses
    color body brightblue default "(https?|ftp)://[\-\.,/%~_:?&=\#a-zA-Z0-9]+" # URL
    color body green default "\`[^\`]*\`" # Green text between ` and `
    color body brightblue default "^# \.*" # Headings as bold blue
    color body brightcyan default "^## \.*" # Subheadings as bold cyan
    color body brightgreen default "^### \.*" # Subsubheadings as bold green
    color body yellow default "^(\t| )*(-|\\*) \.*" # List items as yellow
    color body brightcyan default "[;:][-o][)/(|]" # emoticons
    color body brightcyan default "[;:][)(|]" # emoticons
    color body brightcyan default "[ ][*][^*]*[*][ ]?" # more emoticon?
    color body brightcyan default "[ ]?[*][^*]*[*][ ]" # more emoticon?
    color body red default "(BAD signature)"
    color body cyan default "(Good signature)"
    color body brightblack default "^gpg: Good signature .*"
    color body brightyellow default "^gpg: "
    color body brightyellow red "^gpg: BAD signature from.*"
    mono body bold "^gpg: Good signature"
    mono body bold "^gpg: BAD signature from.*"
    color body red default "([a-z][a-z0-9+-]*://(((([a-z0-9_.!~*'();:&=+$,-]|%[0-9a-f][0-9a-f])*@)?((([a-z0-9]([a-z0-9-]*[a-z0-9])?)\\.)*([a-z]([a-z0-9-]*[a-z0-9])?)\\.?|[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+)(:[0-9]+)?)|([a-z0-9_.!~*'()$,;:@&=+-]|%[0-9a-f][0-9a-f])+)(/([a-z0-9_.!~*'():@&=+$,-]|%[0-9a-f][0-9a-f])*(;([a-z0-9_.!~*'():@&=+$,-]|%[0-9a-f][0-9a-f])*)*(/([a-z0-9_.!~*'():@&=+$,-]|%[0-9a-f][0-9a-f])*(;([a-z0-9_.!~*'():@&=+$,-]|%[0-9a-f][0-9a-f])*)*)*)?(\\?([a-z0-9_.!~*'();/?:@&=+$,-]|%[0-9a-f][0-9a-f])*)?(#([a-z0-9_.!~*'();/?:@&=+$,-]|%[0-9a-f][0-9a-f])*)?|(www|ftp)\\.(([a-z0-9]([a-z0-9-]*[a-z0-9])?)\\.)*([a-z]([a-z0-9-]*[a-z0-9])?)\\.?(:[0-9]+)?(/([-a-z0-9_.!~*'():@&=+$,]|%[0-9a-f][0-9a-f])*(;([-a-z0-9_.!~*'():@&=+$,]|%[0-9a-f][0-9a-f])*)*(/([-a-z0-9_.!~*'():@&=+$,]|%[0-9a-f][0-9a-f])*(;([-a-z0-9_.!~*'():@&=+$,]|%[0-9a-f][0-9a-f])*)*)*)?(\\?([-a-z0-9_.!~*'();/?:@&=+$,]|%[0-9a-f][0-9a-f])*)?(#([-a-z0-9_.!~*'();/?:@&=+$,]|%[0-9a-f][0-9a-f])*)?)[^].,:;!)? \t\r\n<>\"]"
  '';
  programs.msmtp.enable = true;
  programs.mbsync.enable = true;
  services.mbsync.enable = true;
}

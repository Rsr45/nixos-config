{
  config,
  inputs,
  ...
}: {
  ## FIXME
  imports = [
    inputs.sops-nix.homeModules.sops
  ];
  sops = {
    #    defaultSopsFile = "${secretsFile}";
    # defaultSopsFile = "${sopsFolder}/${config.hostSpec.hostName}.yaml";
    validateSopsFiles = false;
    defaultSopsFile = "/home/${config.hostSpec.username}/nixos-config/secrets.yaml";

    age = {
      # automatically import host SSH keys as age keys
      # sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      keyFile = "/home/${config.hostSpec.username}/.config/sops/age/keys.txt";
    };
    # secrets will be output to /run/secrets
    # e.g. /run/secrets/msmtp-password
    # secrets required for user creation are handled in respective ./users/<username>.nix files
    # because they will be output to /run/secrets-for-users and only when the user is assigned to a host.
    secrets = {
      "refresh-token" = {};
      "mail/efe54676" = {};
      "mail/efe45676" = {};
      "mail/muh1ttinefe" = {};
    };
  };

  # use thunderbird with oauth no need for unsecure ways to login to mere email
  # sops.secrets =
  #     {
  #       "mail/efe54676"= {};
  #       "mail/efe45676"= {};
  #     };

  accounts.email.accounts = {
    "efe54676@gmail.com" = {
      primary = true;
      realName = "Muhittin Efe Kaygısız";
      address = "efe54676@gmail.com";
      flavor = "gmail.com";
      # passwordCommand = "secret-tool lookup email efe54676@gmail.com";
      passwordCommand = "cat ${config.sops.secrets."mail/efe54676".path}";
      mbsync = {
        enable = true;
        create = "both";
        expunge = "both";
        remove = "both";
      };
      msmtp.enable = true;
      # thunderbird.enable = true;
      neomutt = {
        enable = true;
        extraConfig = ''
          set record = "+[Gmail]/Sent Mail"
          set postponed = "+[Gmail]/Drafts"
          set trash = "+[Gmail]/Trash"

          named-mailboxes efe54676(a)gmail +Inbox
          named-mailboxes efe54676(a)gmail_Archive "+[Gmail]/All\ Mail"
          named-mailboxes efe54676(a)gmail_Spam "+[Gmail]/Spam"
          named-mailboxes efe54676(a)gmail_Sent "+[Gmail]/Sent\ Mail"
          named-mailboxes efe54676(a)gmail_Trash "+[Gmail]/Trash"
          named-mailboxes efe54676(a)gmail_Drafts "+[Gmail]/Drafts"
          named-mailboxes efe54676(a)gmail_Important "+[Gmail]/Important"
          named-mailboxes efe54676(a)gmail_Starred "+[Gmail]/Starred"
        '';
      };
      notmuch.enable = true;
      notmuch.neomutt.enable = true;
    };
    "efe45676@gmail.com" = {
      realName = "Efe Tetik";
      address = "efe45676@gmail.com";
      flavor = "gmail.com";
      passwordCommand = "cat ${config.sops.secrets."mail/efe45676".path}";
      mbsync = {
        enable = true;
        create = "both";
        expunge = "both";
        remove = "both";
      };
      msmtp.enable = true;
      # thunderbird.enable = true;
      neomutt = {
        enable = true;
        extraConfig = ''
          set record = "+[Gmail]/Sent Mail"
          set postponed = "+[Gmail]/Drafts"
          set trash = "+[Gmail]/Trash"

          named-mailboxes efe45676(a)gmail +Inbox
          named-mailboxes efe45676(a)Fatura +Fatura
          named-mailboxes efe45676(a)Archive "+[Gmail]/All\ Mail"
          named-mailboxes efe45676(a)Spam "+[Gmail]/Spam"
          named-mailboxes efe45676(a)Sent "+[Gmail]/Sent\ Mail"
          named-mailboxes efe45676(a)Trash "+[Gmail]/Trash"
          named-mailboxes efe45676(a)Drafts "+[Gmail]/Drafts"
          named-mailboxes efe45676(a)Important "+[Gmail]/Important"
          named-mailboxes efe45676(a)Starred "+[Gmail]/Starred"
        '';
      };
      notmuch = {
        enable = true;
        neomutt.enable = true;
      };
    };
    "muh1ttinefe@yandex.com" = {
      realName = "muh1ttinefe";
      address = "muh1ttinefe@yandex.com";
      flavor = "yandex.com";
      # passwordCommand = "secret-tool lookup email efe54676@gmail.com";
      passwordCommand = "cat ${config.sops.secrets."mail/muh1ttinefe".path}";
      mbsync = {
        enable = true;
        create = "both";
        expunge = "both";
        remove = "both";
      };
      msmtp.enable = true;
      # thunderbird.enable = true;
      neomutt = {
        enable = true;
        # extraConfig = ''
        # '';
      };
      notmuch.enable = true;
      notmuch.neomutt.enable = true;
    };
  };
}

{
  # pkgsUnstable,
  pkgs,
  ...
}: {
  programs.brave-origin = {
    enable = true;
    nativeMessagingHosts = [
      pkgs.keepassxc
    ];
    extensions = [
      # {id = "cjpalhdlnbpafiamejdnhcphjbkeiagm";} # ublock origin
      {id = "mpbjkejclgfgadiemmefgebjfooflfhl";} # buster captcha solver
      {id = "bkdgflcldnnnapblkhphbgpggdiikppg";} # ddg
      {id = "ndcooeababalnlpkfedmmbbbgkljhpjf";} # scriptcat
      {id = "mnjggcdmjocbbbhaepdhchncahnbgone";} # sponsorblock
      {id = "clngdbkpkpeebahjckkjfobafhncgmne";} # stylus
      {id = "dbepggeogbaibhgnhhndojpepiihcmeb";} # vimium
      {id = "ekhagklcjbdpajgpjgmbionohlpdbjgc";} # zotero
      {id = "oboonakemofpalcgghocfoadofidjkkk";} # keepassxc
      {
        id = "lkbebcjgcmobigpeffafkodonchffocl";
        # name = "Bypass Paywalls Chrome (BPC)";
        updateUrl = "https://gitflic.ru/project/magnolia1234/bpc_updates/blob/raw?file=updates.xml";
      }
    ];
  };
}

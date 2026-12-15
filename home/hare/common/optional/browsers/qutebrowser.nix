{pkgs, ...}: {
  programs.qutebrowser = {
    enable = true;
    settings = {
      colors = {
        webpage.darkmode.enabled = true;
      };
      tabs = {
        favicons.show = "never";
        background = false;
      };
      content.blocking = {
        enabled = true;
        hosts.block_subdomains = true;
        method = "both";
        adblock.lists = import ./extensions/blockLists.nix;
        hosts.lists = [
          "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=1&mimetype=plaintext"
          "https://someonewhocares.org/hosts/hosts"
        ];
      };
    };
    searchEngines = {
      w = "https://en.wikipedia.org/wiki/Special:Search?search={}&go=Go&ns0=1";
      aw = "https://wiki.archlinux.org/?search={}";
      nw = "https://wiki.nixos.org/index.php?search={}";
      g = "https://www.google.com/search?hl=en&q={}";
    };
    greasemonkey = [
      # Privacy and Peace of mind
      (pkgs.fetchurl {
        url = "https://userscripts.adtidy.org/release/adguard-extra/1.0/adguard-extra.user.js";
        sha256 = "07gydr9s8irhs1hj3w2yqzsfgz48gn6kx5y0mnxn3pm8kchwhyjy";
      })
      (pkgs.fetchurl {
        url = "https://codeberg.org/gongchandang49/bypass-all-shortlinks-debloated/raw/branch/main/Bypass_All_Shortlinks.user.js";
        sha256 = "1i6hdvlwi3sqdgnh08csihjbkzl9nx0k99wzf6jmf2vf582n78vy";
      })
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/afreakk/greasemonkeyscripts/1d1be041a65c251692ee082eda64d2637edf6444/youtube_sponsorblock.js";
        sha256 = "sha256-e3QgDPa3AOpPyzwvVjPQyEsSUC9goisjBUDMxLwg8ZE=";
      })
      # Cool stuff that might not work in here though it is good to test.
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/Angel2mp3/Pinterest-Power-Menu/main/PinterestPowerMenu.user.js";
        sha256 = "1y0v7gm3vmh3s98z0j2yc8rk8r8db1q98nx4f789psz61xn9qmkl";
      })
      (pkgs.fetchurl {
        url = "https://update.sleazyfork.org/scripts/432150/Pixiv%20Downloader.user.js";
        sha256 = "1askbr4ylyxif92zigqm2k2vagmapcz1xrq429n3bnqvb8yg56zs";
      })
      (pkgs.fetchurl {
        url = "https://update.greasyfork.org/scripts/24204/Picviewer%20CE%2B.user.js";
        sha256 = "0k85v2491liqzcg1vlzxjv7y55j50f75ij36n5hzcpdk18zsz0q5";
      })
      (pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/qsniyg/maxurl/refs/heads/master/userscript_smaller.user.js";
        sha256 = "0b5z9q8apl40phiizl2vaqzf5lfw8z7k60l035j14vsc63jbj85m";
      })
    ];
  };
}

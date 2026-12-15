{
  pkgs,
  lib,
  config,
  ...
}: {
  xdg.configFile = {
    "tridactyl/tridactylrc" = {
      source = ../../floorp/tridactylrc;
    };
  };

  programs.firefox = {
    profiles = {
      default =
        lib.foldl' lib.recursiveUpdate
        {
          id = 0;
          isDefault = true;
          # userChrome = import ../../userCss/Chrome/default.nix {inherit config lib;};
          # userContent = import ../userCss/Content/default.nix {inherit config lib;};
          # settings = lib.foldl' lib.recursiveUpdate (import ../settings.nix { inherit lib pkgs; }) (import
          #   ../settings-floorp.nix
          #   { inherit lib pkgs; }
          # ) (import ./settings-uiCustomizations.nix { inherit lib pkgs; });

          # settings = lib.foldl' lib.recursiveUpdate {} [
          #   (import ../settings.nix {inherit lib pkgs;})
          # ];

          # extraConfig = builtins.replaceStrings [ "\npref(" ] [ "\nuser_pref(" ] (
          #   builtins.readFile ../phoenix-desktop.js
          # );

          userChrome = ''
            /**
            * Hide sidebar-panel-header (sidebar.revamp: true)
            */
            #sidebar-panel-header {
              display: none;
            }

            /**
            * Dynamic styles
            *
            * Choose when styles below will be activated (comment/uncomment line)
            * - When Sidebery set title preface "."
            * - When Sidebery sidebar is active
            */
            #main-window[titlepreface="."] {
            /* #main-window:has(#sidebar-box[sidebarcommand="_3c078156-979c-498b-8990-85f7987dd929_-sidebar-action"][checked="true"]) { */

              /* Hide horizontal native tabs toolbar */
              #TabsToolbar > * {
                display: none !important;
              }

              /* Hide top window border */
              #nav-bar {
                border-color: transparent !important;
              }

              /* Hide new Firefox sidebar, restyle addon's sidebar */
              #sidebar-main, #sidebar-container, #sidebar-launcher-splitter {
                display: none !important;
              }
              #sidebar-box {
                padding: 0 !important;
                border-radius: 0 !important;
                border: none !important;
              }
              #sidebar-box #sidebar {
                box-shadow: none !important;
                border: none !important;
                outline: none !important;
                border-radius: 0 !important;
              }
              #sidebar-splitter {
                --splitter-width: 3px !important;
                min-width: var(--splitter-width) !important;
                width: var(--splitter-width) !important;
                padding: 0 !important;
                margin: 0 calc(-1*var(--splitter-width) + 1px) 0 0 !important;
                border: 0 !important;
                opacity: 0 !important;
              }

              /* Update background color of the #browser area (it's visible near the
              rounded corner of the web page) so it blends with sidebery color with
              vertical nav-bar. */
              /* #browser {
                background-color: var(--lwt-accent-color) !important;
                background-image: none !important;
              } */

              /* Hide sidebar header (sidebar.revamp: false) */
              #sidebar-header {
                display: none !important;
              }

              /* Uncomment the block below to show window buttons in Firefox nav-bar
              (maybe, I didn't test it on non-linux-tiled-wm env) */
              /* #nav-bar > .titlebar-buttonbox-container,
              #nav-bar > .titlebar-buttonbox-container > .titlebar-buttonbox {
                display: flex !important;
              } */

              /* Uncomment one of the lines below if you need space near window buttons */
              /* #nav-bar > .titlebar-spacer[type="pre-tabs"] { display: flex !important; } */
              /* #nav-bar > .titlebar-spacer[type="post-tabs"] { display: flex !important; } */
            }
          '';

          settings = {
            "extensions.quarantineIgnoredByUser.tridactyl.vim@cmcaine.co.uk" = true;
            # General
            "widget.gtk.libadwaita-colors.enabled" = false;
            "browser.tabs.inTitlebar" = 0;
            "general.autoScroll" = true;
            "media.videocontrols.picture-in-picture.video-toggle.enabled" = false;
            "widget.use-xdg-desktop-portal.file-picker" = 1;
            "widget.use-xdg-desktop-portal.location" = 1;
            "widget.use-xdg-desktop-portal.mime-handler" = 1;
            "widget.use-xdg-desktop-portal.open-uri" = 1;
            "widget.use-xdg-desktop-portal.settings" = 1;

            # Privacy
            "dom.security.https_only_mode" = true;
            "browser.contentblocking.category" = "strict";
            "privacy.trackingprotection.allow_list.baseline.enabled" = true;
            "privacy.trackingprotection.allow_list.convenience.enabled" = true;
            "privacy.resistFingerprinting" = true;
            "privacy.resistFingerprinting.pbmode" = true;
            "privacy.window.maxInnerWidth" = 1600;
            "privacy.window.maxInnerHeight" = 900;
            "privacy.resistFingerprinting.letterboxing" = true;

            # Customization
            "browser.uiCustomization.state" = builtins.toJSON {
              placements = {
                widget-overflow-fixed-list = [];

                unified-extensions-area = [
                  "sponsorblocker_ajay_app-browser-action"
                  "maxurl_qsniyg-browser-action"
                  "magnolia_12_34-browser-action" # bpc
                  "_7a7a4a92-a2a0-41d1-9fd7-1e92480d612d_-browser-action" # stylus
                  "_e58d3966-3d76-4cd9-8552-1582fbc800c1_-browser-action" # buster captcha
                ];

                nav-bar = [
                  "_3c078156-979c-498b-8990-85f7987dd929_-browser-action" # sidebery
                  "back-button"
                  "forward-button"
                  "stop-reload-button"
                  "customizableui-special-spring1"
                  "vertical-spacer"
                  "ublock0_raymondhill_net-browser-action"
                  "urlbar-container"
                  "_5d554479-7cc4-487f-bd25-d8fc67a42602_-browser-action" # fmhy
                  "addon_darkreader_org-browser-action"
                  "customizableui-special-spring2"
                  "downloads-button"
                  "reset-pbm-toolbar-button"
                  "unified-extensions-button"
                  "zotero_chnm_gmu_edu-browser-action"
                  "_aecec67f-0d10-4fa7-b7c7-609a2db280cf_-browser-action" # violentmonkey
                  "_c2c003ee-bd69-42a2-b0e9-6f34222cb046_-browser-action" # auto tab discard
                ];

                toolbar-menubar = ["menubar-items"];
                TabsToolbar = [
                  "tabbrowser-tabs"
                  "new-tab-button"
                  "customizableui-special-spring3"
                  "alltabs-button"
                  "smartwindow-group-tabs-button"
                  "ai-window-toggle"
                ];
                vertical-tabs = [];
                PersonalToolbar = ["personal-bookmarks"];
              };
              seen = [
                "reset-pbm-toolbar-button"
                "magnolia_12_34-browser-action"
                "maxurl_qsniyg-browser-action"
                "ublock0_raymondhill_net-browser-action"
                "_5d554479-7cc4-487f-bd25-d8fc67a42602_-browser-action"
                "_7a7a4a92-a2a0-41d1-9fd7-1e92480d612d_-browser-action"
                "_aecec67f-0d10-4fa7-b7c7-609a2db280cf_-browser-action"
                "sponsorblocker_ajay_app-browser-action"
                "zotero_chnm_gmu_edu-browser-action"
                "_c2c003ee-bd69-42a2-b0e9-6f34222cb046_-browser-action"
                "_e58d3966-3d76-4cd9-8552-1582fbc800c1_-browser-action"
                "addon_darkreader_org-browser-action"
                "_3c078156-979c-498b-8990-85f7987dd929_-browser-action"
                "smartwindow-group-tabs-button"
                "ai-window-toggle"
                "developer-button"
                "screenshot-button"
              ];
              dirtyAreaCache = [
                "unified-extensions-area"
                "nav-bar"
                "TabsToolbar"
                "vertical-tabs"
              ];
              currentVersion = 28;
              newElementCount = 7;
            };
          };

          extensions.force = true;
          extensions = {
            settings = {
              "uBlock0@raymondhill.net".settings = import ../../extensions/ublock/default.nix {inherit lib;};

              "adnauseam@rednoise.org".settings = import ../../extensions/adnauseam/default.nix {inherit lib;};

              "{3c078156-979c-498b-8990-85f7987dd929}".settings = import ../../extensions/sidebery/default.nix {
                inherit config lib;
              };

              "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}".settings = let
                styles = builtins.fromJSON (builtins.readFile ../../extensions/stylus/styles.json);
                # v6.5.29
                # github-dark_user_css = pkgs.fetchurl {
                #   url = "https://raw.githubusercontent.com/StylishThemes/GitHub-Dark/cee30ae0f344e449f9114f4dc35c74942852b460/github-dark.user.css";
                #   hash = "sha256-L2kSdeD73nc3BznKtH2+5/nuai8KX8EDVseJCoTn9VI=";
                # };
              in {
                dbInChromeStorage = true;
                "style-1" =
                  builtins.elemAt styles 0;
              };
            };
          };

          search = import ../../search.nix {inherit pkgs;};
        }
        [
          (import ../../containers.nix {inherit lib pkgs;})
        ];
    };
  };
}

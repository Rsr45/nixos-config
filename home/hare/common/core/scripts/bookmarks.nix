{pkgs, ...}: {
  home.packages = with pkgs; [
    (writeShellApplication {
      name = "bookmarks";
      bashOptions = [
        "errexit"
        "nounset"
        "pipefail"
      ];
      runtimeInputs = with pkgs; [
        procps
        gnused
        coreutils
        dmenu
      ];
      text = ''
        BOOKMARKS_FILE="$HOME/Personal/bookmarks/.bookmarks"

        browser() {
            if [[ "$1" == *".onion"* ]]; then
                tor-browser --new-tab "$@"
            else
                brave-origin "$@"
            fi
        }

        bang_search() {
            local bang="$1"
            local query="$2"
            local encoded
            local url

            encoded="''${query// /+}"

            case "$bang" in
                bing)
                    url="https://www.bing.com/search?q=$encoded"
                    ;;
                np)
                    url="https://search.nixos.org/packages?channel=unstable&query=$encoded"
                    ;;
                no)
                    url="https://search.nixos.org/options?channel=unstable&query=$encoded"
                    ;;
                nw)
                    url="https://wiki.nixos.org/w/index.php?search=$encoded"
                    ;;
                w|wiki|wikipedia)
                    url="https://en.wikipedia.org/w/index.php?search=$encoded"
                    ;;
                g|google)
                    url="https://www.google.com/search?q=$encoded"
                    ;;
                ddg|duckduckgo)
                    url="https://duckduckgo.com/?q=$encoded"
                    ;;
                sp|startpage)
                    url="https://www.startpage.com/sp/search?query=$encoded"
                    ;;
                br|brave)
                    url="https://search.brave.com/search?q=$encoded"
                    ;;
                eco|ecosia)
                    url="https://www.ecosia.org/search?q=$encoded"
                    ;;
                q|qwant)
                    url="https://www.qwant.com/?q=$encoded"
                    ;;
                y|yahoo)
                    url="https://search.yahoo.com/search?p=$encoded"
                    ;;
                ya|yandex)
                    url="https://yandex.com/search/?text=$encoded"
                    ;;
                mj|mojeek)
                    url="https://www.mojeek.com/search?q=$encoded"
                    ;;
                sx|searx)
                    url="https://searx.be/search?q=$encoded"
                    ;;
                kagi)
                    url="https://kagi.com/search?q=$encoded"
                    ;;
                marg|marginalia)
                    url="https://search.marginalia.nu/search?query=$encoded"
                    ;;
                yt|youtube)
                    url="https://www.youtube.com/results?search_query=$encoded"
                    ;;
                *)
                    return 1
                    ;;
            esac

            browser "$url"
        }

        if [[ ! -e "$BOOKMARKS_FILE" ]]; then
            touch "$BOOKMARKS_FILE"
        fi

        INPUT=$(dmenu -p "#B#" < "$BOOKMARKS_FILE")

        if [[ $INPUT == "+"* ]]; then
            INPUT="''${INPUT#+}"

            if [[ $INPUT == *" :: "* ]]; then
                TITLE="''${INPUT%% :: *}"
                URL="''${INPUT##* :: }"

                if [[ $URL == *"."* ]]; then
                    echo "$TITLE :: $URL" >> "$BOOKMARKS_FILE"
                else
                    echo "$TITLE :: $URL.com" >> "$BOOKMARKS_FILE"
                fi
            elif [[ $INPUT == *"."* ]]; then
                echo "$INPUT" >> "$BOOKMARKS_FILE"
            else
                INPUT="''${INPUT}.com" && echo "$INPUT" >> "$BOOKMARKS_FILE"
            fi
        elif [[ $INPUT == "_"* ]]; then
            INPUT="''${INPUT#_}" && sed -i "/$INPUT/d" "$BOOKMARKS_FILE"
        elif [[ $INPUT == "!"* ]]; then
            # The bang is everything up to the first space; the rest is the query.
            BANG="''${INPUT%% *}"
            BANG="''${BANG#!}"

            if [[ $INPUT == *" "* ]]; then
                QUERY="''${INPUT#* }"
            else
                QUERY=""
            fi

            if ! bang_search "$BANG" "$QUERY"; then
                # Unknown bang: search DuckDuckGo with the full input.
                bang_search ddg "$INPUT"
            fi
        elif [[ $INPUT == *" :: "* ]]; then
            URL="''${INPUT##* :: }"
            browser "$URL"
        elif [[ $INPUT == *"."* ]]; then
            browser "$INPUT"
        elif [[ -z $INPUT ]]; then
            exit 0
        else
            brave-origin -new-tab "https://www.duckduckgo.com/search?q=""$INPUT"""
        fi
      '';
    })
  ];
}

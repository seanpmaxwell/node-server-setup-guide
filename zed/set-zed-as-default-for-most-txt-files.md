# Set Zed as the default for most text files

This sets Zed as the default text editor for the major well-known text file types.

## macOS

- You must have `duti` installed.
- You must run this as an admin.

```sh
#!/bin/bash

EXTENSIONS="js jsx mjs cjs ts tsx mts cts css scss sass less styl stylus pcss postcss
html htm xhtml xht shtml phtml svg php
ejs erb hbs handlebars mustache pug jade njk twig liquid astro svelte vue
c h cpp hpp rs go zig swift m java kt scala cs
py rb pl lua r dart ex exs erl hs clj sql sh bash zsh
txt md markdown log csv tsv json yaml yml toml xml ini conf cfg env"

DUTI=$(command -v duti || ls /opt/homebrew/bin/duti /usr/local/bin/duti 2>/dev/null | head -n 1)
if [ -z "$DUTI" ]; then echo "duti not found"; exit 1; fi

# Prompts for your admin password
sudo -v || exit 1
cd /

# Regular accounts have a UID of 501 or higher
for user in $(dscl . -list /Users UniqueID | awk '$2 >= 501 && $1 != "nobody" && $1 !~ /^_/ {print $1}'); do
  uid=$(id -u "$user")
  echo "== $user =="

  # Use the user's login session if they have one
  if sudo launchctl print "gui/$uid" >/dev/null 2>&1; then
    run=(sudo launchctl asuser "$uid" sudo -u "$user" -H)
  else
    run=(sudo -u "$user" -H)
  fi

  applied=0
  skipped=0
  for item in $EXTENSIONS public.plain-text; do
    case "$item" in
      public.*) target="$item" ;;
      *)        target=".$item" ;;
    esac

    if output=$("${run[@]}" "$DUTI" -s dev.zed.Zed "$target" all 2>&1); then
      applied=$((applied + 1))
    elif [[ "$output" == *"dyn."*"error -50"* ]]; then
      skipped=$((skipped + 1))   # type not recognized by macOS
    else
      echo "  $target: $output"
    fi
  done

  echo "  applied: $applied, skipped as unrecognized: $skipped"
done
```

### Here's an example with the commands run individually

```sh
# JavaScript and TypeScript
duti -s dev.zed.Zed .js all
duti -s dev.zed.Zed .jsx all
duti -s dev.zed.Zed .mjs all
duti -s dev.zed.Zed .cjs all
duti -s dev.zed.Zed .ts all
duti -s dev.zed.Zed .tsx all
duti -s dev.zed.Zed .mts all
duti -s dev.zed.Zed .cts all

# Web/CSS
duti -s dev.zed.Zed .css all
duti -s dev.zed.Zed .scss all
duti -s dev.zed.Zed .sass all
duti -s dev.zed.Zed .less all
duti -s dev.zed.Zed .styl all
duti -s dev.zed.Zed .stylus all
duti -s dev.zed.Zed .pcss all
duti -s dev.zed.Zed .postcss all

# Web/HTML
duti -s dev.zed.Zed .html all
duti -s dev.zed.Zed .htm all
duti -s dev.zed.Zed .xhtml all
duti -s dev.zed.Zed .xht all
duti -s dev.zed.Zed .shtml all
duti -s dev.zed.Zed .phtml all
duti -s dev.zed.Zed .php all
duti -s dev.zed.Zed .svg all

# Web/HTML-templates
duti -s dev.zed.Zed .ejs all
duti -s dev.zed.Zed .erb all
duti -s dev.zed.Zed .hbs all
duti -s dev.zed.Zed .handlebars all
duti -s dev.zed.Zed .mustache all
duti -s dev.zed.Zed .pug all
duti -s dev.zed.Zed .jade all
duti -s dev.zed.Zed .njk all
duti -s dev.zed.Zed .twig all
duti -s dev.zed.Zed .liquid all
duti -s dev.zed.Zed .astro all
duti -s dev.zed.Zed .svelte all
duti -s dev.zed.Zed .vue all

# Systems
duti -s dev.zed.Zed .c all
duti -s dev.zed.Zed .h all
duti -s dev.zed.Zed .cpp all
duti -s dev.zed.Zed .hpp all
duti -s dev.zed.Zed .rs all
duti -s dev.zed.Zed .go all
duti -s dev.zed.Zed .zig all
duti -s dev.zed.Zed .swift all
duti -s dev.zed.Zed .m all

# JVM and .NET
duti -s dev.zed.Zed .java all
duti -s dev.zed.Zed .kt all
duti -s dev.zed.Zed .scala all
duti -s dev.zed.Zed .cs all

# Scripting and other languages
duti -s dev.zed.Zed .py all
duti -s dev.zed.Zed .rb all
duti -s dev.zed.Zed .pl all
duti -s dev.zed.Zed .lua all
duti -s dev.zed.Zed .r all
duti -s dev.zed.Zed .dart all
duti -s dev.zed.Zed .ex all
duti -s dev.zed.Zed .exs all
duti -s dev.zed.Zed .erl all
duti -s dev.zed.Zed .hs all
duti -s dev.zed.Zed .clj all
duti -s dev.zed.Zed .sql all
duti -s dev.zed.Zed .sh all
duti -s dev.zed.Zed .bash all
duti -s dev.zed.Zed .zsh all

# Text, data and config
duti -s dev.zed.Zed .txt all
duti -s dev.zed.Zed .md all
duti -s dev.zed.Zed .markdown all
duti -s dev.zed.Zed .log all
duti -s dev.zed.Zed .csv all
duti -s dev.zed.Zed .tsv all
duti -s dev.zed.Zed .json all
duti -s dev.zed.Zed .yaml all
duti -s dev.zed.Zed .yml all
duti -s dev.zed.Zed .xml all
duti -s dev.zed.Zed .toml all
duti -s dev.zed.Zed .ini all
duti -s dev.zed.Zed .conf all
duti -s dev.zed.Zed .cfg all
duti -s dev.zed.Zed .env all
duti -s dev.zed.Zed public.plain-text all
```

## Linux

```sh
{
  grep '^text/' /usr/share/mime/types
  printf '%s\n' \
    application/json application/xml application/yaml application/x-yaml \
    application/toml application/javascript application/sql \
    application/x-shellscript application/x-php application/x-ruby \
    application/x-perl application/x-zerosize image/svg+xml
} | xargs xdg-mime default dev.zed.Zed.desktop
```

# Apply your Zed settings to all users

This takes your current Zed settings and applies them to every user (macOS only).

- You must be logged in as an admin.

```sh
#!/bin/bash

SRC="$HOME/.config/zed/settings.json"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this without sudo, from the account whose settings you want to copy."
  exit 1
fi
if [ ! -r "$SRC" ]; then
  echo "No settings file found at $SRC"
  exit 1
fi

# Prompts for your admin password
sudo -v || exit 1

me=$(id -un)

for user in $(dscl . -list /Users UniqueID | awk '$2 >= 501 && $1 != "nobody" && $1 !~ /^_/ {print $1}'); do
  [ "$user" = "$me" ] && continue

  home=$(dscl . -read "/Users/$user" NFSHomeDirectory | sed 's/^NFSHomeDirectory: //')
  if [ ! -d "$home" ]; then
    echo "$user: no home folder, skipped"
    continue
  fi

  # Write as the target user, so file ownership stays correct
  if (cd / && sudo -u "$user" -H /bin/bash -c '
        set -e
        umask 077
        dir="$1/.config/zed"
        file="$dir/settings.json"
        mkdir -p "$dir"
        if [ -f "$file" ]; then
          cp -p "$file" "$file.bak-$(date +%Y%m%d-%H%M%S)"
        fi
        cat > "$file"
      ' bash "$home") < "$SRC"; then
    echo "$user: updated"
  else
    echo "$user: FAILED"
  fi
done
```

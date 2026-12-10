#!/usr/bin/env bash
# Usage: ./setup-local-ssh-creds.sh <github username> ["Your Name"]
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 GITHUB_USERNAME [\"YOUR NAME\"]" >&2
    exit 1
fi

# Fail early if required tools are missing
missing=()
for cmd in git curl jq ssh-keygen; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if [ "${#missing[@]}" -gt 0 ]; then
    echo "Error: missing required tools: ${missing[*]}" >&2
    exit 1
fi

# Look up the public profile to build the noreply address
PROFILE="$(curl -fsSL "https://api.github.com/users/$1")"
ID="$(jq -r .id <<<"$PROFILE")"
LOGIN="$(jq -r .login <<<"$PROFILE")"
NAME="${2:-$(jq -r '.name // .login' <<<"$PROFILE")}"
EMAIL="${ID}+${LOGIN}@users.noreply.github.com"

echo "Configuring git as: $NAME <$EMAIL>"

git config --global color.ui true
git config --global user.name "$NAME"
git config --global user.email "$EMAIL"

# Empty passphrase, ~/.ssh/id_rsa; skip if a key already exists
mkdir -p ~/.ssh
chmod 700 ~/.ssh
if [ -f ~/.ssh/id_rsa ]; then
    echo "~/.ssh/id_rsa already exists; not overwriting it." >&2
else
    ssh-keygen -t rsa -b 4096 -C "$EMAIL" -f ~/.ssh/id_rsa -N ""
fi

echo
echo "Public key (copy this to GitHub):"
cat ~/.ssh/id_rsa.pub

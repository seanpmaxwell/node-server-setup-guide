sudo apt install curl ca-certificates gpg;
curl -fsSLo githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg
sudo install -m 0755 -d /etc/apt/keyrings
sudo install -m 0644 githubcli-archive-keyring.gpg /etc/apt/keyrings/githubcli-archive-keyring.gpg
rm -f githubcli-archive-keyring.gpg
printf '%s\n' 'Types: deb' 'URIs: https://cli.github.com/packages' 'Suites: stable' 'Components: main' "Architectu>

sudo apt update && sudo apt install gh;
gh --version

rehash; # if macOS use `hash r` if linux

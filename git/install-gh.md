#### `xsel` is need for clipboarding
`dpkg -s pkg >/dev/null 2>&1 || sudo apt-get -y install xsel;`

#### Run install
```
sudo apt update && sudo apt install -y curl ca-certificates gpg
curl -fsSLo githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg
sudo install -m 0755 -d /etc/apt/keyrings
sudo install -m 0644 githubcli-archive-keyring.gpg /etc/apt/keyrings/githubcli-archive-keyring.gpg
rm -f githubcli-archive-keyring.gpg

printf '%s\n' \
  'Types: deb' \
  'URIs: https://cli.github.com/packages' \
  'Suites: stable' \
  'Components: main' \
  "Architectures: $(dpkg --print-architecture)" \
  'Signed-By: /etc/apt/keyrings/githubcli-archive-keyring.gpg' \
  | sudo tee /etc/apt/sources.list.d/github-cli.sources > /dev/null

sudo apt update
sudo apt install -y gh
```

#### Validate
```
hash r;
gh --version;
```

# Tech Tools
My collection of setup guides and scripts: the steps I always have to go through when setting up a new machine or a new NodeJS/PostgreSQL back-end.


## Table of Contents

- **git**
  - [Set up git using SSH](git/git-ssh-setup.md) (uses [setup-local-ssh-creds.sh](git/setup-local-ssh-creds.sh))
  - [Connect a local repo to an existing remote](git/connect-existing-to-origin.md)
- **git-crypt**
  - [Encrypting .env files with git-crypt](gitcrypt/setup.md)
- **Node.js**
  - [Install Node](nodejs/setup/readme.md) (uses [install-node-script.sh](nodejs/setup/install-node-script.sh))
  - [Node.js + TypeScript template](nodejs/template-ts-project/)
- **OrbStack**
  - [Set up OrbStack containers](orbstack/setup.md)
- **PostgreSQL**
  - [Install Postgres](postgres/setup.md)
- **VS Code**
  - [My VS Code settings](vscode/.vscode/settings.json)
- **Zed**
  - [My Zed settings](zed/settings.json)
  - [Apply your Zed settings to all users](zed/apply-zed-settings-to-all-users.md)
  - [Set Zed as the default for most text files](zed/set-zed-as-default-for-most-txt-files.md)


## Set up git

- I recommend [this guide](git/git-ssh-setup.md) because it automates most of the process.

## Install Node

Install node/npm/n (n is a node version manager) all at once. See the [Install Node](nodejs/setup/readme.md) guide for the manual steps.

```sh
curl -fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/nodejs/setup/install-node-script.sh | bash
```

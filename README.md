# NodeJS Server Development Setup Guide
Steps I always have to go through when setting up a new NodeJS/PostgreSQL back-end.


## Table of Contents ##
* [Setup OrbStack Container](#setup-orbstack-container)
* [Setup git](#setup-git)
* [Install Node](#install-node)
* [Unlocking .env file](#encrypt)
* [Database/Postgresql](#database-psql)


## <a name="setup-orbstack-container"></a> Setup OrbStack Container (if using it)

- If you have multiple OrbStack containers, you need to update: `/Users/<whoami>/.ssh/config`
- Remove the angle brackets and don't use quotes. SSH reads quotes as part of the name, so Host "project-1-name" wouldn't match ssh project-1-name.
- Find the names with orb list for machine names and whoami inside the machine for the username.
- Add a machine by copying a Host/User block and adding its alias to the shared Host line at the bottom.

```config
# Added by OrbStack: 'orb' SSH host for Linux machines
# This only works if it's at the top of ssh_config (before any Host blocks).
# This won't be added again if you remove it.
Include ~/.orbstack/ssh/config

# One block per OrbStack machine.
# Host = the short name you'll type (ssh <alias>, or the VS Code host)
# User = <linux-username>@<orbstack-machine-name>  (see `orb list`)

Host project-1
  User <linux-username>@<machine-1-name>

Host project-2
  User <linux-username>@<machine-2-name>

# Shared settings: list every alias from above on this Host line.
Host project-1 project-2
  HostName 127.0.0.1
  Port 32222
  IdentityFile ~/.orbstack/ssh/id_ed25519
  IdentitiesOnly yes
```

- After adding a new container (machine), run `ssh "Host from config file"` so that your computer is authenticated with it.


## <a name="setup-git"></a> Setup git

- I recommend this guide [here](https://github.com/seanpmaxwell/OS-n-Hardware/blob/main/_generic-software-utils/git/git-ssh-setup.md) because it automates most of the process.

## <a name="install-node"></a> Install Node

Follow the steps below OR install node/npm/n (n is a node version manager) all at once: 

```sh
curl -sL fsSl https://raw.githubusercontent.com/seanpmaxwell/node-server-setup-guide/refs/heads/main/install-node-script.sh | bash
```

- Update Ubuntu: `sudo apt-get update`.
- Install node: `sudo apt install nodejs`. Verify it worked with: `node -v`.
- Install npm (node-package-manager): `sudo apt install npm`. Verify with `npm -v`.
- Install n (version manager for node): `sudo npm i -g n`.
- Use 'n' to install the latest lts (long-term-support) version of node: `sudo n lts`.
- Restart the shell to switch to the latest version of node.
- The `.gitignore` file in this repo is also geared towards node and ignores things like the `node_modules/` folder.

## <a name="encrypt"></a> Encrypting .env files with `gitcrypt`
- Run a git commit if you've made any changes to the repo. Must have clean working directory to run unlock.
- Install git-crypt: `sudo apt-get install -y git-crypt`.
- In the terminal, go into the project directory.
- To encrypt a file
- - Make sure the file is specified under .gitattributes
- - run `git-crypt init`
- To decrypt a file
- - Get the gitcrypt key `dev` from someone. ONLY developers which handle deployment should have `prod`. 
- - Place it under `.git/git-crypt/keys/`. (may need to manually create the the parent dirs if they're not there)
- - git-crypt unlock: `git-crypt unlock .git/git-crypt/keys/key_name_here`.
- - To encrypt the files (maybe you need to test if your .gitattributes is working): `git-crypt lock`


### <a name="database-psql"></a> Setup database (Ubuntu)
- Install postgresq.
 - `sudo apt update`
 - `sudo apt install postgresql postgresql-contrib`
 - `sudo service postgresql start`
- To use postgres, we need a role and a database that matches the roles name:
 - `sudo -u postgres createuser --interactive`
  - If you get this error `could not change directory to "/home/user_name": Permission denied` then you maybe need to run `sudo chmod og+rX /home /home/user_name`
  - Enter your linux user name:
  - Enter 'y' for Shall the new role be a superuser?
- Create a new database for the superuser: 
 - `sudo -u postgres createdb "linux user name"`
- Create a password the new pg user: 
 - `sudo -u "linux user name" psql`
 - `\password`
 - Enter a password. <b>DO NOT</b> forget it.
 - `\q`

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
- Create a github account if you don't have one. 
- Install/setup git:
    - `sudo apt install git`
    - `git config --global color.ui true`
    - `git config --global user.name "YOUR NAME"`
    - To stop your Mac's hostname getting into future commits, set your email to the noreply address: `git config --global user.email <github numeric id>+<github user name>@users.noreply.github.com`
    - `ssh-keygen -t rsa -b 4096 -C "YOUR@EMAIL.com"` (just hit enter at all the prompts)
    - `cat ~/.ssh/id_rsa.pub` (copy the output)
    - Go to `https://github.com/settings/keys`
    - Click on the "New SSH key" button in the top right
    - Name it whatever you want.
    - Paste the output from the `cat` command into the key text area.
    - Run `ssh -T git@github.com`. Type yes at the prompt.
    - If if worked you should see:
        - Hi excid3! You've successfully authenticated, but GitHub does not provide shell access.
    - Clone the repo: `git clone git@github.com:seanpmaxwell/repo_name_here`

#### Do the first half of above as a single script:

```sh
#!/usr/bin/env bash
# Usage: ./setup-git.sh "Your Name" "<github numeric id>+<github user name>@users.noreply.github.com"
set -euo pipefail

if [ "$#" -lt 2 ]; then
    echo "Usage: $0 \"YOUR NAME\" \"EMAIL\"" >&2
    echo "Tip: use your GitHub noreply address as EMAIL to keep your hostname out of commits:" >&2
    echo "     <github numeric id>+<github user name>@users.noreply.github.com" >&2
    exit 1
fi

NAME="$1"
EMAIL="$2"

sudo apt install -y git

git config --global color.ui true
git config --global user.name "$NAME"
git config --global user.email "$EMAIL"

# Accept all defaults (empty passphrase, ~/.ssh/id_rsa); skip if a key already exists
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
```

## <a name="install-node"></a> Install Node
- Update Ubuntu: `sudo apt-get update`.
- Install node: `sudo apt install nodejs`. Verify it worked with: `node -v`.
- Install npm (node-package-manager): `sudo apt install npm`. Verify with `npm -v`.
- Install n (version manager for node): `sudo npm i -g n`.
- Use 'n' to install the latest lts (long-term-support) version of node: `sudo n lts`.
- Restart the shell to switch to the latest version of node.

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

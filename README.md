# Tech Tools
My collection of setup guides and scripts: the steps I always have to go through when setting up a new machine or a new NodeJS/PostgreSQL back-end.


## One line installers Quick Glance

#### Git: 
```sh
curl -fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/git/setup-local-ssh-creds.sh | bash -s -- <your github username>
```

After copy-n-pasting the ssh key run: `ssh -T git@github.com`

#### Node:
```sh
curl -fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/nodejs/setup/install-node-script.sh | bash
```

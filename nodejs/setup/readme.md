# Install Node

Do everything at once with the command below (runs [install-node-script.sh](install-node-script.sh)):

```sh
curl -fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/nodejs/setup/install-node-script.sh | bash
```

Or if you prefer to do it manually:

- Update Ubuntu: `sudo apt-get update`.
- Install node: `sudo apt install nodejs`. Verify it worked with: `node -v`.
- Install npm (node package manager): `sudo apt install npm`. Verify with `npm -v`.
- Install n (version manager for node): `sudo npm i -g n`.
- Use `n` to install the latest LTS (long-term support) version of node: `sudo n lts`.
- Restart the shell to switch to the latest version of node.
- The `.gitignore` file in this repo is also geared towards node and ignores things like the `node_modules/` folder.

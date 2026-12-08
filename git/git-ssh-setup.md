# Set up git on your local machine using SSH to authenticate

### 1. Install these dependencies if you don't have them yet

`apt` skips any that are already installed and up to date, and may upgrade ones that are out of date.

```sh
sudo apt update && sudo apt install -y git curl jq openssh-client
```

### 2. Use a script to set your credentials and generate an SSH key

- 2 ways to call the script:
  - Copy **[`setup-local-ssh-creds.sh`](setup-local-ssh-creds.sh)** (in this folder) to your local directory and run it with bash, passing your GitHub username as the first argument.
  - Call the script directly:
    - `curl -fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/git/setup-local-ssh-creds.sh | bash -s -- <your github username>`
- Follow the prompts: don't enter a passphrase unless you want to use it every time you run git push.
- To override the name from your GitHub profile, use `./setup-local-ssh-creds.sh <github username> "Your Name"`.

### 3. Add the public key to GitHub

- The script creates an SSH key; print the key's contents with: `cat ~/.ssh/id_rsa.pub`
- Go to `https://github.com/settings/keys`
- Click on the "New SSH key" button in the top right.
- Paste the output from the `cat` command into the key text area.
- Run `ssh -T git@github.com`. Type yes at the prompt.
- If it worked you should see:
  - `Hi <your_username>! You've successfully authenticated, but GitHub does not provide shell access.`

### 4. Now you should be able to clone a repo with:

- `git clone git@github.com:<your_username>/<repo_name>`

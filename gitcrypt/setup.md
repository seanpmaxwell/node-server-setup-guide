# Encrypting .env files with `git-crypt`

- Run a git commit if you've made any changes to the repo. Must have a clean working directory to run unlock.
- Install git-crypt: `sudo apt-get install -y git-crypt`.
- In the terminal, go into the project directory.
- To encrypt a file:
  - Make sure the file is specified under `.gitattributes`.
  - Run `git-crypt init`.
- To decrypt a file:
  - Get the git-crypt key `dev` from someone. ONLY developers who handle deployment should have `prod`.
  - Place it under `.git/git-crypt/keys/` (you may need to manually create the parent dirs if they're not there).
  - Run git-crypt unlock: `git-crypt unlock .git/git-crypt/keys/key_name_here`.
  - To encrypt the files again (maybe you need to test if your `.gitattributes` is working): `git-crypt lock`.

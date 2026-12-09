# Encrypting .env files with `git-crypt`

- Install git-crypt: `sudo apt-get install -y git-crypt`.
- In the terminal, go into the project directory.
- Commit any changes first. You must have a clean working directory to run unlock.

## Set up encryption (once per repo)

- Create the `dev` and `prod` keys:
  - `git-crypt init -k dev`
  - `git-crypt init -k prod`
- Add the files to encrypt to `.gitattributes`, naming the key for each. Use your own file names:

  ```gitattributes
  .env.development filter=git-crypt-dev diff=git-crypt-dev
  .env.production filter=git-crypt-prod diff=git-crypt-prod
  ```

- Do this **before** committing those files. Anything committed earlier stays unencrypted in the git history.
- Check which files will be encrypted: `git-crypt status`.
- Export the keys so you can share them. Keep them outside the repo and never commit them:
  - `git-crypt export-key -k dev ~/dev.key`
  - `git-crypt export-key -k prod ~/prod.key`

## Decrypt the files

- Get the `dev` key from someone. ONLY developers who handle deployment should have `prod`.
- Unlock with the path to the key file: `git-crypt unlock /path/to/dev.key`.
- To encrypt the files again (maybe you need to test if your `.gitattributes` is working): `git-crypt lock -k dev`.

# Connecting a local repo to an already existing remote repo

Check which remotes are set:

```sh
git remote -v
```

If nothing shows, add the remote. If `origin` shows the wrong URL, use `set-url` in place of `add`:

```sh
git remote add origin https://github.com/USERNAME/REPO.git
git fetch origin
git branch -vv
git branch -r
```

The last two commands show your local branch name and the branches on GitHub. Assuming both are `main`, try:

```sh
git pull --rebase origin main
git push -u origin main
```

This replays your local commits on top of GitHub's, then pushes. It works even if the two histories were started separately.

- **Uncommitted changes:** commit them (or run `git stash`) before pulling.
- **Conflicts:** edit the marked files, `git add` them, then run `git rebase --continue`. To back out, run `git rebase --abort`.
- **Different branch names** (such as local `master`, remote `main`): run `git branch -m main` first.

# Set up OrbStack Container (if using it)

- If you have multiple OrbStack containers, you need to update: `/Users/<whoami>/.ssh/config`
- Remove the angle brackets and don't use quotes. SSH reads quotes as part of the name, so `Host "project-1-name"` wouldn't match `ssh project-1-name`.
- Find the machine names with `orb list`, and the username with `whoami` inside the machine.
- Add a machine by copying a Host/User block and adding its alias to the shared Host line at the bottom.

```ssh-config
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

- After adding a new container (machine), run `ssh <alias>` (the Host from the config file) so that your computer is authenticated with it.

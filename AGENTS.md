# Organization repository guide

This is the public `quantile-co/.github` repository, not an application's
`.github/` directory.

**Maintain this file as a lightweight navigation index.** Only add or update
pointers to repository entry points. Keep policies, runbooks and session notes out of this index.

## Repository map

- [README.md](README.md): usage and development entry points.
- [profile/README.md](profile/README.md): approved public organization profile.
- [.envrc](.envrc): trusted direnv entry into the pinned shell.
- [flake.nix](flake.nix): Factory input, packages and development files.
- [package.json](package.json): workspace tasks.
- [factory.json](factory.json): the checks `factory check` runs.
- [.agents/](.agents/): Factory-managed Amp orb setup and resume hooks.
- [.github/workflows/](.github/workflows/): CI and Renovate workflows.

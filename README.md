# Homebrew tap for saferm

This tap packages the macOS saferm tools, shell templates, and manpages. The
initial formula pins the published saferm commit `9e3ede7` and verifies the
source archive before installation. The formula uses Homebrew's Python.

## Install from the local tap

```sh
brew tap debonet/saferm "$HOME/@homebrew-saferm"
brew install debonet/saferm/saferm
brew test debonet/saferm/saferm
```

The formula exposes `saferemove`, `saferecover`, `safesnapshot`, `safexpunge`,
their compatibility names `saferm` and `safeexpunge`, plus `install-shell`
and `migrate-legacy-dumpster`.

To review the optional shell setup after linking the package, run
`install-shell --dry-run --bin-dir "$(brew --prefix)/bin"`. Use `--apply`
when you're ready to update your startup files. The shared Homebrew bin
directory keeps the aliases usable across formula upgrades.

Use `brew install --skip-link debonet/saferm/saferm` for a side-by-side trial.
Run a trial command directly from the keg:

```sh
"$(brew --prefix debonet/saferm/saferm)/bin/saferemove" --help
```

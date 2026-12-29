# Homebrew tap for saferm

This tap packages the macOS saferm tools, shell templates, and manpages. The
formula pins the published saferm commit `9e3ede7` and verifies the source
archive before installation. The formula uses Homebrew's Python.

## Install with optional shell setup

```sh
brew tap debonet/saferm "$HOME/@homebrew-saferm"
brew trust --command debonet/saferm/install-saferm
brew install-saferm
```

The command completes the Homebrew install and then asks in an interactive
terminal:

```text
Install shell aliases [Y]es/[N]o/[D]ry-run/[?]info
```

**Y** applies the shell settings. **N** or Enter skips setup. **D** previews the
changes and **?** shows the alias targets. Both return to the prompt. In an
unattended install, the command skips shell setup. The setup uses Homebrew's
shared bin directory so the aliases work across upgrades.

The alias targets are:

```text
rm -> saferemove
undel -> saferestore
expunge -> safexpunge
delete -> original rm
ss -> safesnapshot
```

`unrm` also uses `saferestore`. The `saferecover` command remains available.

## Package-only installation

Use `brew install debonet/saferm/saferm` when you want the package by itself.
For a side-by-side trial, run `brew install --skip-link debonet/saferm/saferm`.
Run a command directly from the trial keg:

```sh
"$(brew --prefix debonet/saferm/saferm)/bin/saferemove" --help
```

Test a linked install with `brew test debonet/saferm/saferm`. To test an
unlinked install, add `--force` to the test command.

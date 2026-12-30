# Debonet Homebrew tap

## vdiff and vmerge

Install either terminal tool individually.

```sh
brew install debonet/tap/vdiff
brew install debonet/tap/vmerge
```

Run `vdiff old.txt new.txt` to compare files. Run
`vmerge old.txt new.txt > merged.txt` to save an interactive merge.
Each formula installs its own manual. Open it with `man vdiff` or `man vmerge`.

## saferm

This tap packages the macOS saferm tools, shell templates, and manpages. The
formula pins the published saferm commit `9e3ede7` and verifies the source
archive before installation. The formula uses Homebrew's Python.

## Install with optional shell setup

```sh
brew tap debonet/tap "$HOME/@homebrew-tap"
brew trust --command debonet/tap/install-saferm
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

Use `brew install debonet/tap/saferm` when you want the package by itself.
For a side-by-side trial, run `brew install --skip-link debonet/tap/saferm`.
Run a command directly from the trial keg:

```sh
"$(brew --prefix debonet/tap/saferm)/bin/saferemove" --help
```

Test a linked install with `brew test debonet/tap/saferm`. To test an
unlinked install, add `--force` to the test command.

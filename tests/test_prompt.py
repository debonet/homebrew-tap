import errno
import os
import pty
from pathlib import Path
import select
import subprocess
import tempfile
import time
import unittest

TAP = Path(__file__).resolve().parents[1]
COMMAND = TAP / "cmd" / "brew-install-saferm"
PROMPT = "Install shell aliases [Y]es/[N]o/[D]ry-run/[?]info"


class AliasPromptTests(unittest.TestCase):
    def setUp(self):
        scratch = TAP / "tmp"
        scratch.mkdir(exist_ok=True)
        fixture = tempfile.TemporaryDirectory(dir=scratch)
        self.addCleanup(fixture.cleanup)
        directory = Path(fixture.name)
        self.bin = directory / "prefix" / "bin"
        self.bin.mkdir(parents=True)
        keg = directory / "keg"
        (keg / "bin").mkdir(parents=True)
        (keg / "bin" / "saferestore").touch()
        self.log = directory / "calls"
        brew = directory / "brew"
        self.executable(brew, """
case "$1" in
    install) printf '%s\n' "brew install $2" >> "$CALLS" ;;
    --prefix)
        if [ "$#" = 2 ]; then printf '%s\n' "$KEG"; else printf '%s\n' "$PREFIX"; fi
        ;;
    link)
        printf '%s\n' "brew link $2" >> "$CALLS"
        ln -s "$KEG/bin/saferestore" "$PREFIX/bin/saferestore"
        ;;
    *) exit 1 ;;
esac
""")
        self.executable(keg / "bin" / "install-shell", 'printf "%s\n" "install-shell $*" >> "$CALLS"')
        self.env = {
            **os.environ, "HOMEBREW_BREW_FILE": str(brew), "CALLS": str(self.log),
            "PREFIX": str(self.bin.parent), "KEG": str(keg),
        }

    def executable(self, filename, script):
        filename.write_text("#!/bin/sh\nset -eu\n" + script + "\n")
        filename.chmod(0o700)

    def terminal(self, keys):
        master, slave = pty.openpty()
        try:
            with subprocess.Popen(
                [COMMAND], stdin=slave, stdout=slave, stderr=slave, env=self.env,
            ) as process:
                os.close(slave)
                slave = None
                output = bytearray()
                deadline = time.monotonic() + 5
                sent = False
                try:
                    while True:
                        remaining = max(0, deadline - time.monotonic())
                        if not select.select([master], [], [], remaining)[0]:
                            self.fail(f"Timed out waiting for the prompt process: {bytes(output)!r}")
                        try:
                            chunk = os.read(master, 4096)
                        except OSError as error:
                            if error.errno != errno.EIO:
                                raise
                            break
                        if not chunk:
                            break
                        output.extend(chunk)
                        if not sent and PROMPT.encode() in output:
                            os.write(master, keys)
                            sent = True
                    status = process.wait(timeout=max(0, deadline - time.monotonic()))
                finally:
                    if process.poll() is None:
                        process.kill()
            output = output.decode()
            self.assertEqual(status, 0, output)
            return output
        finally:
            os.close(master)
            if slave is not None:
                os.close(slave)

    def test_info_and_dry_run_return_to_prompt_before_yes(self):
        output = self.terminal(b"?\nd\nY\n")
        self.assertEqual(output.count(PROMPT), 3)
        for mapping in (
            "rm -> saferemove", "undel -> saferestore", "expunge -> safexpunge",
            "delete -> original rm", "ss -> safesnapshot",
        ):
            self.assertIn(mapping, output)
        self.assertEqual(self.log.read_text().splitlines(), [
            "brew install debonet/saferm/saferm",
            "brew link debonet/saferm/saferm",
            f"install-shell --dry-run --bin-dir {self.bin}",
            f"install-shell --apply --bin-dir {self.bin}",
        ])

    def test_no_and_enter_skip_shell_changes(self):
        for keys in (b"N\n", b"\n"):
            with self.subTest(keys=keys):
                self.log.write_text("")
                self.assertIn(PROMPT, self.terminal(keys))
                self.assertNotIn("install-shell", self.log.read_text())

    def test_unattended_install_skips_prompt_and_shell_changes(self):
        result = subprocess.run(
            [COMMAND], input="Y\n", env=self.env, capture_output=True,
            text=True, check=True, timeout=5,
        )
        self.assertNotIn(PROMPT, result.stdout)
        self.assertNotIn("install-shell", self.log.read_text())


if __name__ == "__main__":
    unittest.main()

class Saferm < Formula
  include Language::Python::Shebang

  desc "Recoverable file removal, snapshots, and archive recovery for macOS"
  homepage "https://github.com/debonet/saferm"
  url "https://github.com/debonet/saferm/archive/9e3ede705764e0837dd367d4eda2c0195c2df94c.tar.gz"
  version "0.0.0"
  sha256 "96d7fd2d6e61b588956ef90b9cf5e37c3847a19ca133251b963bb00dc1d3fc79"

  depends_on "python@3.14"
  depends_on :macos

  def install
    commands = %w[install-shell migrate-legacy-dumpster saferecover saferemove safesnapshot safexpunge]
    aliases = %w[safeexpunge saferm]
    rewrite_shebang detected_python_shebang, *commands
    libexec.install(*commands, *aliases, "shell")

    (libexec/"modules/commands").install Dir["modules/commands/*.py"] - ["modules/commands/_coverage_runner.py"]
    (libexec/"modules/picker").install Dir["modules/picker/*.py"]
    (libexec/"modules/storage").install Dir["modules/storage/*.py"]

    bin.install_symlink((commands + aliases).map { |name| libexec/name })
    man1.install Dir["man/man1/*.1"]
  end

  def caveats
    <<~EOS
      After linking the package, preview the optional shell aliases with:
        #{opt_bin}/install-shell --dry-run --bin-dir #{HOMEBREW_PREFIX}/bin

      To apply them, replace --dry-run with --apply.
    EOS
  end

  test do
    %w[install-shell migrate-legacy-dumpster safeexpunge saferecover saferemove saferm safesnapshot safexpunge].each do |name|
      assert_match "usage: #{name} ", shell_output("#{bin}/#{name} --help")
    end

    ENV["ZDOTDIR"] = testpath.to_s
    system bin/"install-shell", "--dry-run", "--shell", "zsh", "--bin-dir", bin
    refute_predicate testpath/".zshrc", :exist?
    assert_predicate man1/"saferm.1", :exist?
    assert_predicate man1/"safeexpunge.1", :exist?
  end
end

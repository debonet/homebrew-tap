class Vdiff < Formula
  include Language::Python::Shebang

  desc "Compare files in an interactive terminal"
  homepage "https://github.com/debonet/vdiff"
  url "https://github.com/debonet/vdiff/releases/download/v0.1.1/vdiff-0.1.1.tar.gz"
  sha256 "cc70a094d6d81bf28b69b33b3c6609f5971ed52a8ca66d46b9c8e5cdb4634034"

  depends_on "python@3.14"

  def install
    rewrite_shebang detected_python_shebang, "modules/vdiff/vdiff_app.py"
    (libexec/"modules/core/picker_core").install Dir["modules/core/picker_core/*.py"]
    (libexec/"modules/vdiff").install "modules/vdiff/vdiff_app.py"
    bin.install_symlink libexec/"modules/vdiff/vdiff_app.py" => "vdiff"
    man1.install "man/man1/vdiff.1"
  end

  test do
    assert_match "usage: vdiff ", shell_output("#{bin}/vdiff --help")
    refute_predicate bin/"vmerge", :exist?
    assert_predicate man1/"vdiff.1", :exist?
    refute_predicate man1/"vmerge.1", :exist?
  end
end

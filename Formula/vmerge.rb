class Vmerge < Formula
  include Language::Python::Shebang

  desc "Merge files by selecting lines in an interactive terminal"
  homepage "https://github.com/debonet/vdiff"
  url "https://github.com/debonet/vdiff/releases/download/v0.1.0/vdiff-0.1.0.tar.gz"
  sha256 "1d40e707812cc4e032921154bdc53254fd8675c36f3668946014e4fd521edaa9"

  depends_on "python@3.14"

  def install
    rewrite_shebang detected_python_shebang, "modules/vmerge/vmerge_app.py"
    (libexec/"modules/core/picker_core").install Dir["modules/core/picker_core/*.py"]
    (libexec/"modules/vmerge").install "modules/vmerge/merge_document.py", "modules/vmerge/vmerge_app.py"
    bin.install_symlink libexec/"modules/vmerge/vmerge_app.py" => "vmerge"
  end

  test do
    assert_match "usage: vmerge ", shell_output("#{bin}/vmerge --help")
    refute_predicate bin/"vdiff", :exist?
  end
end

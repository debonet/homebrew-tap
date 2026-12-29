class Vdiff < Formula
  include Language::Python::Shebang

  desc "Compare files in an interactive terminal"
  homepage "https://github.com/debonet/vdiff"
  url "https://github.com/debonet/vdiff/releases/download/v0.1.0/vdiff-0.1.0.tar.gz"
  sha256 "1d40e707812cc4e032921154bdc53254fd8675c36f3668946014e4fd521edaa9"

  depends_on "python@3.14"

  def install
    rewrite_shebang detected_python_shebang, "modules/vdiff/vdiff_app.py"
    (libexec/"modules/core/picker_core").install Dir["modules/core/picker_core/*.py"]
    (libexec/"modules/vdiff").install "modules/vdiff/vdiff_app.py"
    bin.install_symlink libexec/"modules/vdiff/vdiff_app.py" => "vdiff"
  end

  test do
    assert_match "usage: vdiff ", shell_output("#{bin}/vdiff --help")
    refute_predicate bin/"vmerge", :exist?
  end
end

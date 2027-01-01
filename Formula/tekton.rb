class Tekton < Formula
  desc "3D modeller with an uncomplicated interface, scripted in slate"
  homepage "https://github.com/sysl-lang/tekton"
  version "0.0.4"
  license "ISC"

  # Tekton is written in sysl and its release tarball is built on the author's machine by
  # scripts/package.zsh. Its shaders are Metal Shading Language, so it is for macOS only.
  depends_on arch: :arm64
  depends_on :macos

  url "https://github.com/sysl-lang/tekton/releases/download/v#{version}/tekton-#{version}-darwin-arm64.tar.gz"
  sha256 "8cdb0a8e5aef5419e9f913eedaa0d1cc82370b5305f6e711395b291f79746d7b"

  # What the program is linked with: the kernel every solid comes from, the thread pool, and the window.
  depends_on "libuv"
  depends_on "manifold"
  depends_on "sdl3"

  def install
    bin.install "bin/tekton"
    pkgshare.install Dir["share/tekton/*"]
  end

  test do
    assert_equal "tekton #{version}\n", shell_output("#{bin}/tekton --version")

    # A script run through the kernel, measured and written, with no window.
    (testpath/"block.sl").write <<~SLATE
      val width = param("width", 20)
      show(box(width, 10, 10))
    SLATE

    system bin/"tekton", "--set", "width=40", "--export", testpath/"block.stl", testpath/"block.sl"
    assert_predicate testpath/"block.stl", :size?
    assert_match "4000", shell_output("#{bin}/tekton --set width=40 --report #{testpath}/block.sl")

    # An example that reads the files beside it.
    system bin/"tekton", "--report", pkgshare/"examples/bottle.sl"
  end
end

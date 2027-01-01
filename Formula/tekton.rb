class Tekton < Formula
  desc "3D modeller with an uncomplicated interface, scripted in slate"
  homepage "https://github.com/sysl-lang/tekton"
  version "0.0.5"
  license "ISC"

  # Tekton is written in sysl and its release tarball is built on the author's machine by
  # scripts/package.zsh. Its shaders are Metal Shading Language, so it is for macOS only.
  depends_on arch: :arm64
  depends_on :macos

  url "https://github.com/sysl-lang/tekton/releases/download/v#{version}/tekton-#{version}-darwin-arm64.tar.gz"
  sha256 "af9a319eef262b653b60441aaa7247885af61391f3e8accbd464aa9c0ac7701f"

  # The thread pool and the window. The kernel every solid comes from, Manifold, is carried in libexec with what it
  # needs: a new major version of it takes away the file the program is linked with.
  depends_on "libuv"
  depends_on "sdl3"

  def install
    bin.install "bin/tekton"
    libexec.install Dir["libexec/*"]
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
    assert_operator (testpath/"block.stl").size, :>, 0
    assert_match "4000", shell_output("#{bin}/tekton --set width=40 --report #{testpath}/block.sl")

    # An example that reads the files beside it.
    system bin/"tekton", "--report", pkgshare/"examples/bottle.sl"
  end
end

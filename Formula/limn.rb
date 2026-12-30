class Limn < Formula
  desc "Fast lexical syntax highlighter with ANSI and HTML output"
  homepage "https://github.com/ekesti/limn"
  version "0.10.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/ekesti/limn/releases/download/v0.10.2/limn-v0.10.2-darwin-arm64.tar.gz"
      sha256 "e265aec273ce248a5fec4820c647eaa33b976e6569c9c1d98e2ec30d26ddd335"
    end
    on_intel do
      url "https://github.com/ekesti/limn/releases/download/v0.10.2/limn-v0.10.2-darwin-amd64.tar.gz"
      sha256 "796fb599f115223a437098920a0420b4d3104f637cf45b42e7c5239855d4983b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ekesti/limn/releases/download/v0.10.2/limn-v0.10.2-linux-arm64.tar.gz"
      sha256 "685d843de497bbcc52ef57d834937a6de4ae298748c00ead506399fa0f7c8877"
    end
    on_intel do
      url "https://github.com/ekesti/limn/releases/download/v0.10.2/limn-v0.10.2-linux-amd64.tar.gz"
      sha256 "ba015f962f7026c91c1b8015849c900017206768e64d4cda8cc06f9ae5ea14a5"
    end
  end

  def install
    bin.install "limn"
  end

  test do
    (testpath/"sample.rs").write("fn quartz() {}\n")
    result = shell_output("#{bin}/limn sample.rs")
    assert_match "quartz", result
    assert_includes result, "\e[38;2;"
  end
end

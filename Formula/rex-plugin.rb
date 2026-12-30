class RexPlugin < Formula
  desc "Floating file finder and LazyGit shortcuts for Rex terminals"
  homepage "https://github.com/bqx619/rex-plugin"
  url "https://github.com/bqx619/rex-plugin/releases/download/v0.1.0/rex-plugin-0.1.0.tar.gz"
  sha256 "83d61c5e0294e93997297bf412b9ef8ac1e3335fbdd5503455099f2add14d56d"
  license "MIT"

  depends_on "bat"
  depends_on "fzf"
  depends_on "glow"
  depends_on "lazygit"
  depends_on "xan"

  uses_from_macos "perl"

  def install
    bin.install "bin/rex-plugin"
    libexec.install Dir["libexec/*"]
  end

  def caveats
    <<~EOS
      With the Rex CLI on your PATH, configure the shortcuts and reload Rex:
        rex-plugin setup

      In a terminal pane, press Option+F for files or Option+G for LazyGit.

      Remove the managed settings before uninstalling:
        rex-plugin unset
    EOS
  end

  test do
    assert_match "setup", shell_output("#{bin}/rex-plugin --help")
    assert_path_exists libexec/"init.lua"
    (testpath/"sample.md").write("# Quartz\n")
    assert_match "Quartz", shell_output("#{libexec}/preview sample.md")
    (testpath/"table.csv").write("name,score\nAda,42\n")
    table = shell_output("#{libexec}/preview table.csv")
    assert_match "Ada", table
    assert_match "│", table
  end
end

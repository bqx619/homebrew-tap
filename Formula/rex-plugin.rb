class RexPlugin < Formula
  desc "Floating file finder and LazyGit shortcuts for Rex terminals"
  homepage "https://github.com/bqx619/rex-plugin"
  url "https://github.com/bqx619/rex-plugin/releases/download/v0.2.0/rex-plugin-0.2.0.tar.gz"
  sha256 "4765eddcc75f2d1193af7ea7c424744ed9fc02ceebf8257e7fa67d820d847e20"
  license "MIT"

  depends_on "bat"
  depends_on "bqx619/tap/limn"
  depends_on "fd"
  depends_on "fzf"
  depends_on "glow"
  depends_on "lazygit"
  depends_on "xan"

  uses_from_macos "less"
  uses_from_macos "perl"

  def install
    bin.install "bin/rex-plugin"
    libexec.install Dir["libexec/*"]
    %w[bat fd fzf glow limn xan].each do |tool|
      (libexec/"tools").install_symlink formula_opt_bin(tool)/tool
    end
  end

  def caveats
    <<~EOS
      With the Rex CLI on your PATH, configure the shortcuts and reload Rex:
        rex-plugin setup

      In a terminal pane, press Option+F for files or Option+G for LazyGit.

      In the file finder, drag the divider or press Ctrl+R to change the layout.
      Press Ctrl+O to read wide lines and q to return.

      Remove the managed settings before uninstalling:
        rex-plugin unset
    EOS
  end

  test do
    assert_match "setup", shell_output("#{bin}/rex-plugin --help")
    assert_path_exists libexec/"init.lua"
    assert_predicate libexec/"tree", :executable?
    (testpath/"sample.rs").write("fn quartz() {}\n")
    rust = shell_output("#{libexec}/preview sample.rs")
    assert_equal shell_output("#{libexec}/tools/limn sample.rs"), rust
    assert_includes rust, "\e[38;2;"
    (testpath/"sample.md").write("# Quartz\n")
    assert_match "Quartz", shell_output("#{libexec}/preview sample.md")
    (testpath/"table.csv").write("name,score\nAda,42\n")
    table = shell_output("#{libexec}/preview table.csv")
    assert_match "Ada", table
    assert_match "│", table
  end
end

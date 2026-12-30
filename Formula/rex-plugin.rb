class RexPlugin < Formula
  desc "Floating file finder and LazyGit shortcuts for Rex terminals"
  homepage "https://github.com/bqx619/rex-plugin"
  url "https://github.com/bqx619/rex-plugin/releases/download/v0.3.0/rex-plugin-0.3.0.tar.gz"
  sha256 "f339d24222720f58beacf33266ffd8cefeaa670d37c856fb966e8372c4e440e2"
  license "MIT"

  depends_on "bat"
  depends_on "fd"
  depends_on "fzf"
  depends_on "glow"
  depends_on "lazygit"
  depends_on "xan"

  uses_from_macos "perl"

  def install
    bin.install "bin/rex-plugin"
    libexec.install Dir["libexec/*"]
    %w[bat fd fzf glow xan].each do |tool|
      (libexec/"tools").install_symlink formula_opt_bin(tool)/tool
    end
  end

  def caveats
    <<~EOS
      With the Rex CLI on your PATH, configure the shortcuts and reload Rex:
        rex-plugin setup

      In a terminal pane, press Option+F for files or Option+G for LazyGit.

      In the file finder, drag the divider or press Ctrl+R to change the layout.
      Press Tab for a full preview and Esc to return. Press g to jump to a line.

      Remove the managed settings before uninstalling:
        rex-plugin unset
    EOS
  end

  test do
    assert_match "setup", shell_output("#{bin}/rex-plugin --help")
    assert_path_exists libexec/"init.lua"
    assert_predicate libexec/"tree", :executable?
    assert_predicate libexec/"reader", :executable?
    (testpath/"sample.rs").write("fn quartz() {}\n")
    rust = shell_output("#{libexec}/preview sample.rs")
    assert_includes rust, "\e["
    assert_match "1 fn quartz() {}", rust.gsub(/\e\[[0-9;]*m/, "")
    (testpath/"sample.md").write("# Quartz\n")
    assert_match "Quartz", shell_output("#{libexec}/preview sample.md")
    (testpath/"table.csv").write("name,score\nAda,42\n")
    table = shell_output("#{libexec}/preview table.csv")
    assert_match "Ada", table
    assert_match "│", table
  end
end

class ZedRequirement < Requirement
  fatal true
  cask "zed"

  satisfy(build_env: false) { which("zed") }
end

class RexPlugin < Formula
  desc "Floating file finder and LazyGit shortcuts for Rex terminals"
  homepage "https://github.com/bqx619/rex-plugin"
  url "https://github.com/bqx619/rex-plugin/releases/download/v0.7.0/rex-plugin-0.7.0.tar.gz"
  sha256 "a16ca142bb12362ec8bf746f5fb00831f5f3d8a301d7a5b02f756eca7cb2f694"
  license "MIT"

  depends_on "bat"
  depends_on "fd"
  depends_on "fzf"
  depends_on "glow"
  depends_on "lazygit"
  depends_on "xan"
  depends_on ZedRequirement

  uses_from_macos "perl"

  def install
    bin.install "bin/rex-plugin"
    libexec.install Dir["libexec/*"]
    %w[bat fd fzf glow xan].each do |tool|
      (libexec/"tools").install_symlink formula_opt_bin(tool)/tool
    end
    system libexec/"tools/bat", "cache", "--build", "--source", libexec, "--target", libexec/"bat-cache"
  end

  def caveats
    <<~EOS
      With the Rex and Zed CLIs on your PATH, configure the shortcuts and reload Rex:
        rex-plugin setup

      In a terminal pane, press Option+F for files or Option+G for LazyGit.

      In the file finder, drag the divider or press Ctrl+R to change the layout.
      Press Tab for a full preview and Esc to return. Enter opens the file in Zed from either view.
      For remote projects, configure SSH in Zed and enable Remote Control in Rex.

      Remove the managed settings before uninstalling:
        rex-plugin unset
    EOS
  end

  test do
    assert_match "setup", shell_output("#{bin}/rex-plugin --help")
    assert_path_exists libexec/"init.lua"
    assert_path_exists libexec/"glow.json"
    assert_path_exists libexec/"themes/Merino.tmTheme"
    assert_path_exists libexec/"bat-cache/metadata.yaml"
    assert_path_exists libexec/"tree"
    assert_predicate libexec/"reader", :executable?
    assert_match "quitOnTopLevelReturn: true", (libexec/"lazygit.yml").read
    assert_path_exists libexec/"remote"
    (testpath/"sample.rs").write("fn quartz() {}\n")
    rust = shell_output("#{libexec}/preview sample.rs")
    assert_includes rust, "\e[31mfn"
    assert_includes rust, "\e[35mquartz"
    refute_match(/\e\[(?:38|48);2;/, rust)
    assert_match "1 fn quartz() {}", rust.gsub(/\e\[[0-9;]*m/, "")
    (testpath/"sample.md").write("# Quartz\n")
    markdown = shell_output("#{libexec}/preview sample.md")
    assert_match "Quartz", markdown
    refute_match "# Quartz", markdown
    (testpath/"tree-state").write("")
    ENV["REX_PLUGIN_TREE"] = (testpath/"tree-state").to_s
    assert_match "sample.md", shell_output("perl #{libexec}/tree list")
    (testpath/"table.csv").write("name,score\nAda,42\n")
    table = shell_output("#{libexec}/preview table.csv")
    assert_match "Ada", table
    assert_match "│", table
  end
end

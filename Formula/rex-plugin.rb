class RexPlugin < Formula
  desc "Floating file finder and LazyGit shortcuts for Rex and Herdr"
  homepage "https://github.com/bqx619/rex-plugin"
  url "https://github.com/bqx619/rex-plugin/releases/download/v0.10.0/rex-plugin-0.10.0.tar.gz"
  sha256 "d5ecfc0ce259f1450bd1448a64c226d15d789db0b14d4547984ceb178da09539"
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
    system libexec/"tools/bat", "cache", "--build", "--source", libexec, "--target", libexec/"bat-cache"
  end

  def caveats
    <<~EOS
      For Rex, put the Rex CLI on your PATH and run
        rex-plugin setup

      For Herdr desktop, open the app once. With herdr-app and hc on your PATH, run
        rex-plugin setup --herdr

      No editor is required. Files open in the system default app.
      See rex-plugin --help for optional editor settings.

      After upgrades, open a new floating block. Your enabled tools stay the same.
      If Rex still has rex-plugin 0.7 or earlier loaded, open the local finder once
      or run rex config reload to activate automatic updates.

      In a terminal pane, press Option+F for files or Option+G for LazyGit.

      In the file finder, drag the divider or press Ctrl+R to change the layout.
      Press Tab for a full preview and Esc to return. Enter opens the file from either view.
      Remote files open as downloaded copies by default.

      Before uninstalling, remove the settings for each app you configured.
        rex-plugin unset           # Rex
        rex-plugin unset --herdr   # Herdr desktop
    EOS
  end

  test do
    assert_match "system default app", shell_output("#{bin}/rex-plugin --help")
    assert_path_exists libexec/"init.lua"
    assert_path_exists libexec/"launch.lua"
    assert_path_exists libexec/"herdr.js"
    assert_path_exists libexec/"herdr-setup"
    assert_predicate libexec/"herdr-finish", :executable?
    assert_predicate libexec/"open-ssh", :executable?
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

    # Only the system opener is available. Never launch a desktop app during brew test.
    (testpath/"open").write <<~SH
      #!/bin/sh
      printf '%s\\n' "$@"
    SH
    (testpath/"open").chmod 0755
    with_env(PATH: testpath.to_s, REX_PLUGIN_EDITOR: nil, REX_PLUGIN_SSH: nil) do
      assert_equal (testpath/"sample.rs").to_s, shell_output("#{libexec}/edit #{testpath}/sample.rs").chomp
    end
  end
end

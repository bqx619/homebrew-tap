# Homebrew Tap

## [Rex Plugin](https://github.com/bqx619/rex-plugin)

Open fzf with a directory tree and live file previews (**Option + F**) or LazyGit (**Option + G**) in a floating Rex or Herdr desktop terminal. Both start in the current pane directory and use the terminal palette.

[Compare the Merino Light and Dark previews](https://github.com/bqx619/rex-plugin/tree/main/docs/appearance). The formula prepares a private bat theme cache and leaves your regular bat settings intact.

```sh
brew tap bqx619/tap
brew trust --formula bqx619/tap/rex-plugin
brew install bqx619/tap/rex-plugin
rex-plugin setup
```

Skip the trust command on older Homebrew versions without it. The final command configures Rex and reloads it automatically.

For [Herdr desktop](https://github.com/bqx619/rex-plugin#herdr-desktop), open Herdr once and use `rex-plugin setup --herdr` in place of the final command. You can also enable both apps independently. Remove the Herdr settings with `rex-plugin unset --herdr` before uninstalling.

Press **Tab** for a full preview and **Esc** to return. Enter uses the system default application and downloads a copy for remote files. For direct project editing, install the appropriate CLI and add `--editor zed` or `--editor winc` to either setup command. See [Opening files](https://github.com/bqx619/rex-plugin#opening-files) for remote SSH details. At the top level of LazyGit, Esc closes the floating block.

After initial setup, run `brew upgrade` as usual. The next floating block picks up the update and keeps your enabled tools. If Rex still has rex-plugin v0.7.0 or earlier loaded, see the [one-time migration notes](https://github.com/bqx619/rex-plugin#upgrade).

To remove the managed shortcuts and uninstall the package, run these commands in order.

```sh
rex-plugin unset
brew uninstall rex-plugin
```

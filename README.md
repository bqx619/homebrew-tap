# Homebrew Tap

## [Rex Plugin](https://github.com/bqx619/rex-plugin)

Open fzf with a directory tree and live file previews (**Option + F**) or LazyGit (**Option + G**) in a floating Rex terminal. Both start in the current pane directory.

```sh
brew tap bqx619/tap
brew trust --formula bqx619/tap/rex-plugin
brew install bqx619/tap/rex-plugin
rex-plugin setup
```

Skip the trust command on older Homebrew versions without it. Setup requires the Rex CLI and reloads Rex automatically.

Press **Tab** for a full preview and **Esc** to return to the finder. Code uses bat with line numbers.

To upgrade, run `brew upgrade bqx619/tap/rex-plugin` followed by `rex-plugin setup`.

To remove the managed shortcuts and uninstall the package, run these commands in order.

```sh
rex-plugin unset
brew uninstall rex-plugin
```

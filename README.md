<img src="logo.svg" width="96" alt="NewRig logo">

# NewRig

Sets up a fresh Windows install: apps and tweaks from one PowerShell command.

```powershell
irm https://newrig.dev/win | iex
```

- Installs, updates and uninstalls 126 apps with `winget`.
- Applies 43 tweaks. Each old setting is backed up first, so you can undo it.
- Removes apps that come with Windows, and switches your DNS server.
- News: [Discord](https://discord.gg/qeeZaUWebt). Bugs and questions: [Issues](https://github.com/6z9y/NewRig/issues).
- To add an app or tweak, add a line to the lists in `NewRig.ps1`.
- App logos live in `icons.json`.
- Translations live in `tr.json` (app) and `tr.js` (site).

The site lives in this repo too: `index.html`, `faq.html`, `terms.html`, `404.html`, `_headers`, `_redirects`, `wrangler.jsonc` and `.assetsignore`.

## License

[MIT](LICENSE). Logos, icons and fonts: [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

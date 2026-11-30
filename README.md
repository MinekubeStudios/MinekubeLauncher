<div align="center">
  <img src="packages/assets/branding/minekube-launcher-logo.png" alt="Minekube Launcher" width="620">

  # Minekube Launcher 🎮

  **A cleaner home for your Minecraft instances, mods, and modpacks.**

  <a href="https://github.com/MinekubeStudios/MinekubeLauncher/releases/latest">⬇️ Releases</a>
  ·
  <a href="https://github.com/MinekubeStudios/MinekubeLauncher/issues">🐛 Report a problem</a>
</div>

---

## ✨ About

Minekube Launcher is an open-source desktop launcher for organizing and playing modded Minecraft. It brings a Minekube look and a set of launcher-focused customizations to a Rust-powered desktop application with a Vue and TypeScript interface.

> **A note on services:** Minekube Launcher is an independent rebrand of the Modrinth App, not a separate mod hosting platform. Mod discovery, versions, and related metadata continue to use Modrinth's services.

## 🚀 Highlights

| Feature | What it offers |
| --- | --- |
| 🧩 **Organize Minecraft instances** | Keep separate game setups and modded profiles in one place. |
| 📦 **Work with modpacks** | Import `.mrpack` files and supported Prism Launcher / MultiMC instance archives. |
| 🔎 **Find Minecraft content** | Browse and install content using the Modrinth catalog and API. |
| 🎨 **Make it yours** | Customize the launcher's appearance, themes, and animation settings. |
| 👤 **Minecraft sign-in** | Connect a Microsoft account when you want to play Minecraft. |
| 🔄 **Keep up to date** | Supported releases can provide in-app update notifications and installation. |

## 📥 Download

Visit the [GitHub Releases page](https://github.com/MinekubeStudios/MinekubeLauncher/releases/latest) to check for the latest available build. Windows installer builds are the currently supported packaged release target. Download the installer from a release and follow its prompts to install.

## 🧰 Build on Windows

Download the repository source with **Code → Download ZIP** and extract it into
a new folder. On Windows, double-click `build-windows.bat`; it installs the
required build tools through `winget` and creates an unsigned NSIS installer in
`target/release/bundle/nsis/`. If `winget` is unavailable, install **App
Installer** from the Microsoft Store first. You can also build from **Actions →
Minekube Launcher (build) → Run workflow** and download the installer artifact
from the run summary. See [`MINEKUBE_LAUNCHER.md`](MINEKUBE_LAUNCHER.md#building-the-windows-installer)
for manual setup and more detail.

## 🛠️ Technology

- **Desktop shell:** Tauri
- **Core:** Rust
- **Interface:** Vue 3 and TypeScript
- **Workspace:** pnpm and Cargo

## 🤝 Contributing

Bug reports, ideas, and code contributions are welcome. Before opening an issue, please check whether it has already been reported. For a proposed change, open a pull request with a short explanation of the problem and how you tested the change.

- [Open an issue](https://github.com/MinekubeStudios/MinekubeLauncher/issues)
- [Browse open pull requests](https://github.com/MinekubeStudios/MinekubeLauncher/pulls)

## 🔐 Privacy and security

Please do not post passwords, access tokens, private keys, or other sensitive data in issues or pull requests. If you discover a security vulnerability, report it privately to the repository maintainers rather than publishing exploit details.

## 📄 License and credits

Minekube Launcher is based on the [Modrinth App](https://github.com/Modrinth/code) and is distributed under **GPL-3.0-only**. See [`LICENSE`](LICENSE) and [`COPYING.md`](COPYING.md) for the applicable license and attribution details.

Minekube Launcher is an independent project and is not affiliated with, endorsed by, or an official product of Modrinth, Microsoft, or Mojang. Minecraft is a trademark of Mojang Studios.

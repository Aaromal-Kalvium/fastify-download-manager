# RillFetch for Windows Â· Preview 13

RillFetch is an independent fork of [Mister Download Manager](https://github.com/anefzaoui/misterdownloadmanager). It can split a supported file across Wi-Fi, Ethernet and USB tethering. One connection is enough for ordinary downloads. The server must support byte ranges for bonding, and combining connections can be slower on some networks.

**Modified 14 December 2026.** This source snapshot packages the 0.5.2-based RillFetch changes, including the Windows dashboard, multi-adapter range scheduling, adapter budgets, persistent transfer graphs, Link Grabber recovery, page import and a local signed update flow. See [Changes and licensing](NOTICE.md). Original credits and warranty notices remain in place.

## Help build RillFetch

This is a **source preview**. There is no official Windows download yet. Read the [open dependency findings](VULNERABILITIES.md) before testing.

We are looking for a **volunteer technical co-maintainer** with Rust and Windows networking experience. Start with a review or a reproducible test. [Find an opening or task](https://github.com/Aaromal-Kalvium/rillfetch-download-manager/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22) and see [how reviews work](CONTRIBUTING.md). This is an unpaid community project. Testers with one network are welcome.

## Build an isolated Windows copy

Use a 64-bit Windows machine with Rust stable (1.95 or newer, MSVC toolchain), Visual Studio C++ Build Tools, a Windows SDK and Git. Run PowerShell from this directory. The first build downloads registry and pinned Git dependencies. Fetching needs internet access.

~~~powershell
cargo fetch --locked
cargo build --locked -p mdm-app
New-Item -ItemType Directory -Force target/sandbox/data | Out-Null
Copy-Item target/debug/misterdownloadmanager.exe target/sandbox/RillFetch.exe
./target/sandbox/RillFetch.exe
~~~

Keep the sandbox separate from installed copies. The adjacent data folder enables portable mode. A normal developer build needs no signing key. The Cargo package name and binary stem are inherited from MDM. The dashboard version comes from tools/preview-version.txt.

## Where to start

- [Architecture and bonding](ARCHITECTURE.md) explains how transfers move through the app.
- [Contributing](CONTRIBUTING.md) lists tests and review requirements.
- [Security and releases](SECURITY.md) explains trust boundaries and pending release work.
- [Source audit](AUDIT.md) records what was checked and what still needs review.

The files under upstream/ describe the original project. Its installer, donation links, releases and issue tracker belong to MDM. RillFetch has a [project issue tracker](https://github.com/Aaromal-Kalvium/rillfetch-download-manager/issues) and [release destination](https://github.com/Aaromal-Kalvium/rillfetch-download-manager/releases). The Windows installer accepts local signed packages. Automatic online installation is disabled.

See [notice review](NOTICE-REVIEW.md) and [dependency scan](VULNERABILITIES.md). To rebuild the fork icons on Windows, run ./tools/icon/build-rillfetch.ps1 before building.

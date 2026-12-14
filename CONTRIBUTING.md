# Contributing to Fastify

Start with a reproducible issue and a small patch. State the expected and actual behavior, Windows version and whether the issue affects one connection or bonding. Use synthetic URLs and a fresh portable profile. Include tests that fail before the change. Preserve author credits, existing license headers and the GPL terms for covered changes.

## Local checks

Run the build in README.md first. From the source root run these commands.

~~~powershell
cargo test --locked -p mdm-engine --lib --test e2e
cargo test --locked -p mdm-app --bin misterdownloadmanager -- live_limits batch_crash app::fastify settings:: grabber dialogs:: help:: crashui::
cargo build --locked -p mdm-crash --example crashy
cargo test --locked -p mdm-crash --lib --test e2e
~~~

The second command runs a focused subset. The recovery tests terminate their own isolated subprocesses. Never point them at a user profile. Check 500 links with 400 selected, two destinations and exactly one queue entry per selected address. Resize the dashboard and check Review and Cancel. For bonding, record adapter payload totals and checksums. Separate loopback validation from physical throughput measurements. Obtain consent before using metered connections.

## Review

The maintainer reviews the diff, test evidence, dependency and license changes, permissions and exposure of user information. Request a second review for update verification, authentication, deletion or recovery changes. Keep signing and publication separate from ordinary code review. Never give contributors a private release key or run untrusted changes in a signing environment.
The crash suite deliberately stops a disposable example under a monitor. Build it with debug symbols for stack resolution. The upstream website check needs a separate site build.

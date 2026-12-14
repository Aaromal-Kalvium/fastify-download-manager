# How RillFetch works

## A download from paste to disk

1. The dashboard in crates/app/src/rillfetch.rs accepts links and renders the transfer list, inspector and history. The page collector in crates/engine/src/sites/mod.rs handles supported public links. Browser-only verification may still be required.
2. crates/app/src/grabber.rs groups links and stores recoverable reviews. crates/app/src/app.rs commits queue entries. On recovery, previously queued addresses must remain identifiable and excluded from bulk selection. Preserve both destination folders and unchecked entries.
3. The app discovers interfaces in crates/app/src/netwatch.rs. The request setup in app.rs excludes disabled or exhausted adapters, keeps an unlimited primary and assigns eligible secondary connections. Authenticated, proxied and unsupported transfers have separate paths. Do not assume every download uses bonding.
4. crates/engine/src/net.rs binds sockets. crates/engine/src/download.rs assigns byte ranges, checks overlap and tracks accepted payload per connection. Secondary connections have a three-second connect or idle read timeout followed by a 15-second cooldown. A resumable job can wait for an eligible connection after a disconnect.
5. PayloadGrant holds an in-flight allowance. Accepted bytes count toward usage. Dropping the grant returns the unused allowance. Session counters are in memory. Daily and monthly ledgers use local calendar periods and atomic file replacement. File payload excludes transport overhead. A carrier can report higher use.
6. The app stores transfer samples with the item. Check speed_history totals against the file size and compare the final checksum with an independent expected value.

## Maintenance boundaries

The Windows UI uses egui. Route selection and settings belong in the app. Range integrity, retries and cancellation belong in the engine. Keep protocol-specific changes isolated. The separate extension and native messaging components are outside the minimum desktop build. Application profiles, review files, cookies, URLs, manifests and crash dumps can contain private data.

The Windows update UI in crates/app/src/preview.rs embeds the public verification key and tools/install-preview.ps1. The installer verifies the signed release metadata and staged bytes, waits for exit, backs up the previous executable and verifies the replacement. No online RillFetch distribution service is configured.

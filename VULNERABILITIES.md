# Dependency review · 14 December 2026

Scope: OSV batch queries for the 916 external package/version entries in Cargo.lock, plus four distinct Git revisions. All four revision queries returned no matching advisories. Matching a Git fork by its registry name and version is approximate. No claim is made about unpublished issues, bundled third-party source inside dependencies or non-Rust programs.

## Changes in the candidate

Updated serde_json 1.0.154 → 1.0.157, url 2.5.8 → 2.5.9 and rmcp 3.8.0 → 3.9.0. The rescan no longer returns RUSTSEC-2026-0649, 0650, 0659, 0592 or 0462. Five maintenance warnings and three affected libraries remain. glib has two identifiers for the same issue.

## Remaining matches

| Dependency | Advisory | In Windows desktop normal or build tree |
|---|---|---|
| chrono 0.4.45 | [RUSTSEC-2026-0543](https://osv.dev/vulnerability/RUSTSEC-2026-0543) — chrono is unmaintained | Yes |
| glib 0.18.5 | [GHSA-wrw7-89jp-8q8g](https://osv.dev/vulnerability/GHSA-wrw7-89jp-8q8g) — Unsoundness in `Iterator` and `DoubleEndedIterator` impls for `glib::VariantStrIter` | No |
| glib 0.18.5 | [RUSTSEC-2024-0429](https://osv.dev/vulnerability/RUSTSEC-2024-0429) — Unsoundness in `Iterator` and `DoubleEndedIterator` impls for `glib::VariantStrIter` | No |
| proc-macro-error 1.0.4 | [RUSTSEC-2024-0370](https://osv.dev/vulnerability/RUSTSEC-2024-0370) — proc-macro-error is unmaintained | No |
| ringbuf 0.4.8 | [RUSTSEC-2026-0293](https://osv.dev/vulnerability/RUSTSEC-2026-0293) — Double free / use-after-free in `Consumer::skip` and `Consumer::clear` when an element's `Drop` panics | Yes |
| ruzstd 0.7.3 | [RUSTSEC-2026-0344](https://osv.dev/vulnerability/RUSTSEC-2026-0344) — Decompression bomb in `ruzstd`: a tiny input can exhaust memory (OOM) | No |
| zbus_names 4.3.5 | [RUSTSEC-2026-0371](https://osv.dev/vulnerability/RUSTSEC-2026-0371) — `zbus_names` is unmaintained | No |
| zvariant 5.15.1 | [RUSTSEC-2026-0370](https://osv.dev/vulnerability/RUSTSEC-2026-0370) — `zvariant` is unmaintained | No |
| zvariant_derive 5.15.1 | [RUSTSEC-2026-0372](https://osv.dev/vulnerability/RUSTSEC-2026-0372) — `zvariant_derive` is unmaintained | No |

## Decisions

- ringbuf 0.4.8 is pulled in by librqbit-utp 0.7.0. The advisory requires a panic during element destruction. The inspected stream_tx.rs uses SharedRb<Heap<u8>>. Bytes have no panicking destructor. Keep the advisory open until the dependency supports 0.5.2 or newer and reassess if the element type changes. No unsafe version override was applied.
- chrono is a maintenance warning. Track replacement or resumed upstream maintenance.
- glib and ruzstd remain in the wider lockfile. Apply the upstream fixes (glib 0.20.0 and ruzstd 0.9.1 or newer) before shipping affected targets or tooling. No non-Windows build is cleared by this review.
- Reproduce with Python 3.11+, requests and python tools/scan_dependencies.py. It sends public package coordinates and Git revisions to OSV and writes JSON results under target/. Use cargo tree --locked -p mdm-app --edges normal,build on the target machine to distinguish the desktop build from the wider workspace.

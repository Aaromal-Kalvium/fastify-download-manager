# RillFetch source review · 14 December 2026

## Scope

This historical report describes the local snapshot before GitHub publication. For current reporting and contribution instructions see SECURITY.md and CONTRIBUTING.md.

This is a private working candidate based on RillFetch Preview 13. It contains changes after the installed build. No update package or release was published. The primary Cargo workspace is GPL-3.0-or-later and preserves the original MDM credits, license, upstream documentation and bundled asset notices. The base directory did not include Git history.

## Dependency and artwork evidence

The Windows metadata inventory now has 667 package records including 14 workspace crates. Each of the 653 external packages has a versioned notice file. See NOTICE-REVIEW.md for the original 25 cases. Standard terms are labeled where no individual license file was available. This is an inventory, not a legal opinion.

The supplied SVG did not establish who could license it. It and its rendered desktop icon set are excluded from this candidate. The candidate uses newly drawn geometric icons with source under tools/icon. The installed program and older local archive still have the original artwork. Use the reviewed archive for any further work. The MDM source artwork, embedded font notices, third-party icon licenses and DB-IP attribution remain with the source.

VULNERABILITIES.md records the known-advisory checks and the residual risks. Review them before enabling public distribution. Run python tools/scan_dependencies.py with the requests package to refresh results. The tool sends public package identities and pinned commits to OSV.

## Repository and privacy

The private GitHub repository is configured for bug reports, crash reports, a security policy and categorized release notes. The source candidate points to the new issue forms and Releases page. The inherited MDM help site, upstream credits and sponsorship links remain separate. No online RillFetch installer or auto-publishing workflow has been enabled. Private repository access is needed to use the GitHub links. A private repository has no dedicated confidential reporting channel in this setup. Follow SECURITY.md.

The source packer checks selected path, binary and credential patterns. The public GitHub repository identifier is permitted. Two synthetic localhost credentials in upstream proxy tests and an updater fixture with two short text placeholders were inspected individually. The staged tree has no production profile, executable, signing selector or private key. tools/rillfetch-public.xml is the update verification public key. A pattern scan cannot detect every possible secret.

Run python tools/check_source.py before packaging. With --pack it writes a new sibling archive, reads back every entry against its source SHA-256 and writes a separate digest. Move the previous archive aside before creating another with the same name. Do not distribute the unreviewed older archive.

## Build and test evidence

The locked Windows development build completed using cached dependencies after the dependency updates. The engine passed 113 unit and 58 integration tests. The desktop app passed 48 selected tests including help forms and restart recovery. The crash package passed 18 unit and three end-to-end tests using a disposable crash example. Three tests were skipped across the runs, including the upstream generated website check. Compiler warnings remain. No clean-machine or non-Windows build was run.

The repository contains reporting and release configuration only, alongside a README and license. This source ZIP is a local candidate. Review the package again before publishing a release. Regenerate the dependency inventory and notices whenever the lockfile changes.

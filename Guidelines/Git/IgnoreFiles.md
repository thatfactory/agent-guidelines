# Git Ignore Files

Use the shared [`.gitignore` template](../../Templates/.gitignore) for new Xcode projects and Swift packages. It covers generated Xcode and Swift Package Manager state plus the local output, caches, and credentials used by supported Node.js, Python, App Store, and ThatFactory development tooling.

The template deliberately does not ignore `Package.resolved`, `.xcodeproj`, or `.xcworkspace` files. Decide whether a package lockfile belongs in source control based on the package's role, and keep authored Xcode project and workspace definitions tracked. Narrow generated files are ignored instead of ignoring containers that may hold shared configuration.

## Choosing shared patterns

Ignore generated files such as AppleDouble metadata (`._*`), temporary files (`*.tmp`) and incomplete downloads (`*.crdownload`). The template also excludes local files that may contain secrets. A `.zshrc` can set credentials and PKCS#12 bundles (`*.p12` and `*.pfx`) can contain private keys. Check for intentional shell configuration and certificate fixtures before adopting these rules.

Keep authored documents and fixtures eligible for tracking. A `.pem` file may hold a public certificate, a `.key` file may be a Keynote presentation and a `.numbers` spreadsheet may be a deliverable. For local downloads or browser sessions, prefer an exact path or dedicated directory over `*.partial`, `cookies*.json` or `storage-state*.json`. Use `/tmp/` for a project that generates files only in its root temporary folder. An unanchored `tmp/` also hides nested fixtures.

## Consumer reconciliation

Compare a consumer's active `.gitignore` patterns with the template without requiring comments, blank lines, section order, or duplicate rules to match. Before applying the incoming template to the consumer's root `.gitignore`, check for tracked paths it would match from the consumer root.

```sh
git ls-files -ci --exclude-from=AgentGuidelines/Templates/.gitignore
```

Review matches and later negations before adding missing shared patterns. Preserve template spelling, consumer rule order and negation semantics. Report conflicts instead of changing behavior silently. Git keeps tracking files that match a new rule. Never remove them from the index automatically.

Treat every active consumer pattern that is not in the template as a project-specific entry. Do not remove it or silently accept it. Report it to the repository owner so they can choose whether the reusable template should gain the pattern or the consumer should retain it as a local exception.

When the repository owner chooses a local exception, document the rationale immediately above the entry in the consumer `.gitignore` using `# Project-specific: <rationale>`. A concrete non-placeholder rationale marks that entry as reviewed, so later completion audits may accept it without reporting it again. Keep exception comments and their patterns adjacent; each independently motivated group needs its own rationale.

Remove a local rationale only once the adopted template covers the same paths. Verify representative paths with `git check-ignore -v --no-index -- <path>`. A matching rule starting with `!` re-includes the path. Do not copy ignored caches or generated artifacts into the repository merely to make the comparison pass.

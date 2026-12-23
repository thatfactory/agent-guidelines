# MCP interfaces

Offer a Model Context Protocol (MCP) interface when an agent can usefully access a project capability. One adapter can serve several projects. Keep domain APIs independent of the protocol. Using [Xcode MCP](Xcode/MCP.md) during development does not establish a project interface.

## Repository decision

Keep exactly one `## MCP` section in the root `AGENTS.md`, outside synchronized contracts. Write each field once on its own line. Choose one decision for the repository. Record each distinct interface in the same `Interface` field or link from it to a local inventory. If the project both owns and shares adapters, choose `Implements` and also document the shared bindings and reasons. Keep private mappings available to the auditor without publishing them.

### Implements

Identify the server or client, target, capability and source location.

```markdown
## MCP

Decision: Implements
Interface: CatalogMCP registers lookup_item in Sources/CatalogMCP/Tools.swift.
```

### Shared

Name the owning adapter and the binding that exposes this project’s contribution. Explain why a separate adapter would duplicate it.

```markdown
## MCP

Decision: Shared
Interface: catalog-mcp registers lookup_item using this package’s catalog reader.
Reason: Another server would repeat the same lookup against the same data.
```

### Skipped

Give a concrete project-specific reason. Omit `Interface`. Include a reason to revisit the decision when useful.

```markdown
## MCP

Decision: Skipped
Reason: These helpers arrange live views. They have no standalone data or actions outside the host app.
```

## Standing dependency approval

The official Swift MCP SDK (`modelcontextprotocol/swift-sdk`, product `MCP`) and its required transitive dependencies have standing owner approval for the MCP adapter and its tests only. Add or update them within that scope without asking for separate approval. This satisfies a dependency approval step in a plan. Respect explicit project restrictions on this use.

Record the source, role, targets, license, security, maintenance and update policy in the consumer’s dependency documentation. Cite this standing approval and retain [resolution evidence](#latest-stable-sdk). Keep the SDK out of domain libraries. Other SDKs, independent use of transitive packages and unrelated targets follow the [external dependency policy](Development.md#external-dependencies).

## Static audit

The offline setup validator checks the declaration’s structure. During each completion audit, inspect the source at the audited revision. For an implementation, locate the target and a concrete tool, resource or prompt registration or client operation. For shared coverage, locate the corresponding binding in the owner’s source. A plan, empty target or unused dependency is insufficient. For a skip, check that the reason fits the project and that source evidence does not contradict it. A justified skip needs no SDK lookup.

Use static inspection only, including after an adapter change or SDK upgrade. This check requires no build, launch, handshake, tool discovery, sample call, account access, deployment inspection or runtime test. Each project owns its functional verification. A pass establishes presence or a justified skip and applicable SDK currency.

## Latest stable SDK

For each distinct owning adapter, including shared owners, check the [official Swift SDK for MCP](https://www.swift.org/blog/swift-sdk-for-mcp-reaches-1.0/) once per audited revision and dependency graph.

1. Verify the target links the `MCP` product from `https://github.com/modelcontextprotocol/swift-sdk.git`. Inspect the applicable top-level SwiftPM or Xcode [Package.resolved](https://docs.swift.org/main/documentation/packagemanagerdocs/resolvingpackageversions/) or equivalent existing resolution evidence for that commit if the lockfile is intentionally untracked. A manifest lower bound alone cannot prove the selected version.
2. At audit time, check the [latest official stable release](https://github.com/modelcontextprotocol/swift-sdk/releases/latest) or [release API](https://api.github.com/repos/modelcontextprotocol/swift-sdk/releases/latest). Resolve the published tag to its commit, peeling any annotated tag. Compare both the selected version and revision with the release version and commit. Keep moving versions out of the decision and policy.
3. Record the owner and audited commit, source location, resolution evidence, selected version and revision, release URL, tag, commit and UTC lookup time. Report a wrong source, prerelease, stale version or revision mismatch as failed. Missing owner, release or resolution evidence leaves the result unverified. Neither outcome passes. Leave dependency changes to a separate authorized update.

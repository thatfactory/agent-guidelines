# Development

## Starting a task

Apply the [task checkout instructions](../Templates/AGENTS.md#task-checkout) from the repository root `AGENTS.md` before updating guidelines or beginning implementation. Run `git status --short --branch --untracked-files=all` in the checkout the owner uses. Once it is clean, a command such as `git switch --no-track -c <task-branch> origin/main` after a fetch starts the branch at the remote tip without moving local `main`. Substitute the repository's actual remote and default branch. Using a remote tip still requires a clean working directory and index.

## Implementation scope

Before adding code or work, ask **what would fail if we left this out?** Keep the simplest maintainable solution that meets the request, follows the existing architecture and protects supported behavior. Use the project's actual scale, trust boundaries and failure modes. A single-user tool may need recovery from an interrupted write. Future tenants alone do not justify a permissions system.

Consider runner time and token use across the whole workflow. Read relevant context on demand. When delegating, give each agent a distinct outcome and share existing results. Reuse valid evidence when relevant inputs and trust conditions match. Repeat expensive work only when it answers a new question, prior evidence is insufficient or a required check calls for it. For example, retain an independent CI rebuild when reproducibility matters and reuse its verified output for later checks.

Before handoff, remove speculative additions from your change. Preserve required checks and safeguards. If an existing requirement causes redundant work, flag it for the owner before changing it.

## Optional platform capabilities

Each product chooses the system integrations, devices and window configurations it supports. Suggest a capability when it would help someone do a concrete task. For example, a frequently repeated action might merit an App Shortcut. The owner can adopt it, defer it or omit it. The audit accepts each choice without an exception record.

Scope implementation checks to behavior the product already promises or the owner requested. An app offering a shortcut to add an item should verify that action from Shortcuts. An app supporting a defined range of window sizes should verify changes within that range. Additional integrations, screens and device poses are suggestions and carry no release gate. Core engineering requirements, including [Swift concurrency and actor isolation](Swift/Swift.md#state-and-isolation), remain mandatory for the code that ships.

## Reusability first

Look for an existing implementation first. Extend a suitable package within the authorized scope. Introduce a new abstraction or package only when it serves a concrete consumer need, removes actual duplication or enforces a current architectural boundary. Keep likely extension points easy to change without implementing hypothetical variants.

## External dependencies

ThatFactory applications, games, and reusable packages are first-party by default. Do not introduce a new third-party source or binary dependency during normal feature development. Prefer Apple platform APIs, the Swift standard library, code owned by the current repository, or a focused ThatFactory-owned package. If reusable capability is missing, implement it natively at the appropriate boundary and consider extracting it into a first-party package when it can serve multiple consumers.

Do not add a third-party dependency merely to save implementation time, reduce code volume, or avoid learning a platform API. Do not make an external dependency acceptable by hiding it behind a first-party wrapper.

Unless these guidelines explicitly pre-approve the dependency for that role, an exception requires explicit approval from the repository owner for the specific dependency and use before changing the dependency graph. If approved, record the decision in durable repository documentation in the same change, such as the architecture document or an ADR. Record the dependency and source, purpose and target scope, why a native or first-party implementation is not appropriate, relevant license, security, and maintenance considerations, version or update policy when material, and the approval context. Do not infer approval from an execution plan, pull-request description, agent choice, or transient chat that merely mentions or uses the dependency. Regardless of where explicit approval occurs, reflect the exception in durable repository documentation.

An existing approved dependency does not authorize a different dependency. Expanding an existing third-party dependency to a new target or runtime role requires the same approval and documentation. Routine version updates that do not change the approved role remain governed by the intentional consumer-update workflow in [Packages](Packages.md).

For this policy, a third-party dependency is externally maintained source or binary code linked into or shipped with the product, including externally maintained Swift packages, vendored libraries, frameworks or XCFrameworks, CocoaPods, Carthage dependencies, and equivalent runtime libraries. Apple system frameworks and the Swift standard library are platform dependencies, not third-party dependencies. Packages maintained by ThatFactory are first-party dependencies.

Tooling dependencies explicitly required by these shared guidelines, such as documentation or build plugins used only by tooling, are pre-approved for that documented role. They must not be linked into or shipped with product runtime targets unless the repository owner separately approves and documents that use.

For networking, follow [Networking](Networking.md), including its narrow [standing dependency approval](Networking.md#standing-dependency-approval) and capability-gap requirements. That approval does not make every Apple-maintained package a platform dependency.

Before requesting approval for an MCP dependency, apply the [Swift MCP SDK standing approval](MCP.md#standing-dependency-approval). Follow the [latest stable SDK check](MCP.md#latest-stable-sdk) for both owned and shared adapters.

CocoaPods and Carthage are forbidden in every ThatFactory project and are not eligible for the exception process above. Use Swift Package Manager for package dependencies.

## Guidelines version

Before changing a project, verify that it uses the latest released version of `agent-guidelines`. Check the project's `AgentGuidelines/VERSION` against the latest release, update the subtree or equivalent when it is behind, and read the updated applicable guides before starting implementation. This check is manual and must be performed at the beginning of each project task.

## Guidelines changes in pull requests

Keep `AgentGuidelines/` tracked so consumers retain a reproducible, versioned copy for agents and CI. Do not add the subtree to `.gitignore`. Instead, add this rule to the consumer's tracked `.gitattributes` so GitHub collapses synchronized guideline files in pull-request diffs by default while reviewers can still expand them:

```gitattributes
# Synced from thatfactory/agent-guidelines; keep tracked but collapse GitHub diffs.
AgentGuidelines/** linguist-generated
```

Keep each subtree update in its own commit. In the pull-request description, state the old and new guideline versions and link to the central release or pull request where the guideline changes were reviewed. Continue validating the checked-in subtree in CI. Because generated-file diffs are collapsed by default, never edit the subtree locally; make shared changes in the source repository and consume a tagged release.

## Completion audit

For application work, run the applicable [app identity and menu bar checks](../.agents/skills/agent-guidelines-audit/SKILL.md#audit-app-identity-and-menu-bar-focus) before committing or pushing. Reuse evidence for the same build when the relevant inputs are unchanged.

For meaningful UI changes, complete [visual verification before review](Xcode/MCP.md#visual-verification-before-review). For runtime interaction, follow [Device Hub, physical devices, and simulators](Xcode/DeviceInteraction.md) together with the consumer's local environment constraints. Plan the observable outcome and cleanup before starting a session.

Before claiming implementation is complete, handing work to the user, preparing, opening, or updating a pull request, declaring merge readiness, or preparing a release, invoke `$agent-guidelines-audit`.

If the skill is not discoverable in a subtree consumer, read and follow its [SKILL.md](../.agents/skills/agent-guidelines-audit/SKILL.md) directly. The audit is a final verification gate, not a substitute for reading and applying the relevant guidelines during implementation. Resolve in-scope findings and rerun affected checks before handoff. Do not broaden the requested scope merely to satisfy the audit.

For subtree consumers, the audit runs `AgentGuidelines/Scripts/validate_consumer_setup.swift` to detect drift in the [root contracts and consumer integration](../README.md#add-to-a-consumer), including the [Post-merge cleanup contract](../Templates/AGENTS.md#post-merge-cleanup). User-level global Codex instructions are outside this repository audit.

## Post-merge cleanup

After each in-scope pull request merges, run the [post-merge audit](../.agents/skills/agent-guidelines-audit/SKILL.md#audit-post-merge-cleanup) in every affected repository, even if the pre-merge audit passed.

1. Verify the merged PR, its final head and the resulting commit. Check the original checkout for staged, unstaged and untracked changes and inspect `git worktree list` for other checkouts using the task branch.
2. Switch the original checkout to the default branch, update it from its upstream with a fast-forward-only pull and prune stale remote-tracking refs. Verify that the default branch and upstream tips match. A local branch ahead of upstream can pass a fast-forward-only pull.
3. Before deleting a local task branch, verify its current tip is included in the updated default branch. For a squash merge, verify instead that the local tip matches the final PR head and that the squash commit is on the updated default branch. Only then delete the merged local feature branch. Leave unrelated branches alone.
4. Confirm the remote feature branch is absent when the repository deletes merged branches automatically. Query the remote directly. Verify the final checkout is clean and synchronized and the local task branch is absent before declaring completion.

If the checkout is dirty, another worktree uses the branch, synchronization fails or merge evidence is missing, stop the affected cleanup, preserve the branch and report the exact blocker. Never discard changes, reset a divergent branch or force-delete a branch with unverified work.

## Logging

Applications own their orchestration, lifecycle, and product-domain diagnostics. Follow the shared [logging guide](Logging.md) and rely on each dependency to log its own implementation. Do not duplicate or reformat package-internal operations in the application log.

Treat observability as part of implementing or changing stateful, asynchronous, fallible, or lifecycle-oriented behavior. Before handoff, trace those boundaries and verify that privacy-safe AppLogger events distinguish the outcomes needed to diagnose the behavior in context. Merely adding the dependency or linking its product is not sufficient. Keep pure value and utility code silent when it has no meaningful event boundary, and record that deliberate decision in the handoff rather than manufacturing noisy logs.

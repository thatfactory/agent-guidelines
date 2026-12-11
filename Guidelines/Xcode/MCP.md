# Xcode MCP and Visual Verification

Use Xcode as the primary source for Apple documentation, project knowledge, builds, tests, previews, simulator/device interaction, and diagnostics.

Apple documents external agent access through [`xcrun mcpbridge`](https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode). Xcode must be open with the relevant project or package, and external-agent access must be enabled in Xcode settings.

## Codex and Xcode

Codex reads the task, repository instructions and relevant design, edits the checkout, and decides what evidence each change needs. Xcode provides Apple tools for the open project. Codex uses their results to fix discrepancies and prepare the verified change for review.

```text
                           ┌───────────────────┐
                           │       Codex       │
                           │   Primary agent   │
                           └───────────────────┘
                                     │
              ┌──────────────────────┴──────────────────────┐
              v                                             v
┌───────────────────────────┐                 ┌───────────────────────────┐
│       Existing tools      │                 │      Apple Xcode MCP      │
│   Git, Figma, CLI, CI/CD  │                 │      xcrun mcpbridge      │
└───────────────────────────┘                 └───────────────────────────┘
                                                            │
                                  ┌─────────────────────────┼─────────────────────────┐
                                  v                         v                         v
                       ┌─────────────────────┐   ┌─────────────────────┐   ┌─────────────────────┐
                       │    Documentation    │   │       Previews      │   │      Simulator      │
                       │    SDK knowledge    │   │  Visual validation  │   │  Runtime validation │
                       └─────────────────────┘   └─────────────────────┘   └─────────────────────┘
```

For a new connection, enable external agent access in Xcode and register Apple's bridge with `codex mcp add xcode -- xcrun mcpbridge`. Use `codex mcp list` and inspect the tools the active project exposes. For UI work, exercise the changed interaction before reporting what the person will see. [Apple’s external agent setup](https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode)

## Tool priority

1. Use Xcode MCP for Apple documentation search and operations on an open Xcode project or package.
2. Use official Apple web documentation when Xcode documentation search is unavailable or an external reference is useful.
3. Use XcodeBuildMCP only when Xcode MCP is unavailable or cannot complete the required operation.

Discover the tools exposed by the active Xcode server. Tool prefixes and exact names can vary by client; do not hardcode a server prefix when the active tool catalog can be inspected.

## Documentation lookup

- Search current Apple documentation before using an API whose signature, availability, behavior, or replacement may have changed.
- Prefer the documentation returned by the installed Xcode toolchain for SDK-sensitive work.
- Use Xcode-provided skills for specialized current workflows such as SwiftUI modernization, security auditing, device interaction, and C bounds safety.
- Distill durable project policy into local documentation; do not copy an exported Apple skill into a repository.

### Specialized skill selection

Discover the installed skills and read the references relevant to the task before applying SDK-specific changes. These names are discovery hints from current Xcode exports, not guarantees that a host exposes a skill or tool with that exact name. If a relevant skill is unavailable, use current official Apple documentation and report any unresolved limitation.

The [reviewed import history](../../XcodeSkills/history.json) identifies the source build and each skill’s fingerprint. Start with the linked sections when that skill changes. Each row identifies shared documentation to review. Consumer adoption follows the [optional platform capabilities policy](../Development.md#optional-platform-capabilities).

| Exported skill | Guides and sections to review |
| --- | --- |
| `adopt-c-bounds-safety` | [C-family interoperability](../Swift/Swift.md#c-family-interoperability) for pointer contracts and incremental adoption |
| `app-intents-specialist` | [App Intents](../AppIntents.md) for actions, entities and execution, [Localization](../Localization.md) for system-facing text |
| `app-intents-whats-new-27` | [App Intents](../AppIntents.md) for schema and runtime availability, [system-surface verification](../AppIntents.md#verify-the-promised-system-surface) for AppIntentsTesting and discovery |
| `app-resizability` | [App resizability](../Design/AppResizability.md) for scene geometry and live resizing, [SwiftUI](../Swift/SwiftUI.md#system-control-placement) for adaptive bars |
| `audit-xcode-security-settings` | [Xcode security audits](Security.md) for target-specific assessment and [project settings](ProjectSettings.md) for the shared baseline |
| `building-document-based-swiftui-applications` | [Document-based SwiftUI apps](../Swift/DocumentApps.md) for document ownership, coordinated I/O, autosave and migration |
| `device-interaction` | [Device interaction](DeviceInteraction.md) for session ownership, targeting and evidence, [SwiftUI](../Swift/SwiftUI.md#required-interaction-evidence) for presentation scenarios |
| `modernize-tests` | [Unit and integration testing](../Testing/UnitTesting.md) for framework choice, suite lifecycle, confirmations and concurrency |
| `swiftui-specialist` | [SwiftUI](../Swift/SwiftUI.md) for identity and data flow, [Animations](../Design/Animations.md) for motion, [Localization](../Localization.md) for strings, bundles and layout |
| `swiftui-whats-new-27` | [Modern APIs and scope](../Swift/SwiftUI.md#modern-apis-and-scope) for migration, [system control placement](../Swift/SwiftUI.md#system-control-placement) for toolbar overflow |
| `xctrace` | [Profiling](#profiling) for selecting and interpreting a trace, [image rendering](../Swift/SwiftUI.md#image-rendering) for measuring an affected workload |

Translation also uses Xcode’s localization coordinator and String Catalog tools. Consult the [translation workflow](../Localization.md#agent-workflow) when those tools or the localization references in a mapped skill change.

### Profiling

Inspect the selected toolchain’s `xctrace` help, choose an Instruments template for the symptom and record the affected interaction. Match the trace interval to the observed delay. For a hang, distinguish a busy main thread from one waiting on work before attributing the cause. Repeat the same workload to verify a fix. Keep SDK adoption and profiling scoped to the task and supported targets.

## Project operations

- Prefer Xcode project-aware file, target, build-setting, issue, build, test, preview, and documentation tools when available.
- Build the smallest relevant target or scheme first.
- Read Xcode diagnostics and fix the first root failure before retrying broadly.
- Run focused tests before the full affected suite.
- Keep the project open and active throughout a multi-step Xcode MCP workflow.

## SwiftUI previews

After a meaningful SwiftUI change:

1. Build the affected target.
2. Render or refresh the relevant preview when Xcode exposes preview tooling.
3. Inspect errors and warnings from the preview and build.
4. Verify representative states, localization, accessibility sizes, and appearances when relevant to the task.
5. If preview tooling is unavailable or insufficient, run the feature in a simulator or device session.

## Build, run, and interaction

Use runtime interaction when static compilation cannot establish that a user-visible workflow behaves correctly. Follow [Device Hub, physical devices, and simulators](DeviceInteraction.md) for authorization, tool and skill discovery, signed builds, session ownership, hierarchy and screenshot targeting, keyboard diagnostics, evidence, and cleanup. Keep consumer-specific destinations and CI/Canvas constraints in the consumer's `AGENTS.md`.

## Reporting

State:

- what target, scheme, preview, test, simulator, or device was used;
- what behavior was exercised;
- whether build and runtime diagnostics were clean;
- what visual evidence was inspected;
- what could not be verified and why.

# Unit, Integration and UI Testing

## Framework choice

- Use Swift Testing (`import Testing`) for new unit and integration tests.
- Use Swift Testing for all UI automation and migrate existing XCTest UI tests. Keep `measure`-based performance tests in XCTest, including those that drive the UI.
- Keep unrelated unit and integration test migrations separate from a focused feature or fix.
- After removing XCTest, add direct imports such as Foundation when the test relied on XCTest's transitive exports.

## UI automation

Starting with [Xcode 27.3](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes), Swift Testing can drive [XCUIAutomation](https://developer.apple.com/documentation/updates/xcuiautomation) directly in a UI testing bundle. Use `import Testing` and `import XCUIAutomation`. Mark UI suites or test functions `@MainActor`. Keep the UI test target, host app and automation APIs in place.

1. Inventory all UI test targets, schemes, test plans and CI selections. Map every existing UI scenario to a Swift Testing `@Test`. Separate any performance measurements from functional tests in mixed suites. If a required runner lacks support, record the toolchain blocker and keep migration open.
2. Replace `XCTestCase` lifecycle hooks with per-test setup and cleanup. Preserve launch arguments, permissions, fixtures, waits and failure attachments. Use `try #require` where a failed prerequisite must stop the test, including assertions previously governed by `continueAfterFailure = false`. An automation failure can restart the runner, so make setup repeatable.
3. Update test identifiers and filters. Check discovery and run the migrated cases through the same plans and CI selections on supported destinations. Reconcile results against the inventory, including skips and expected failures. A green run that dropped scenarios leaves migration incomplete.

## Structure

- Organize test intent with `// Given`, `// When`, and `// Then` where the phases are meaningful.
- Prefer `struct` suites. Use a reference type only when lifecycle or identity requires it.
- Initialize per-test fixtures in the suite initializer when setup is needed. Swift Testing creates a fresh suite instance for each instance test; initialization is not once-per-suite setup shared across tests.
- Use a `final class` or actor suite when per-instance cleanup requires `deinit`; a `struct` suite cannot provide a deinitializer. Do not use that cleanup as a once-per-suite teardown mechanism.
- Keep each test focused on one behavior and name it in domain language.
- Mirror production physical folders under the test target.
- Put reusable mocks and fixtures under the test target's `Mocks/` folder.
- Use shared test tags for recurring classification and keep their declarations alphabetical. Prefer small composable tags that can be combined to describe a test without repeating ad hoc metadata.
- Add a short `///` comment describing each mock's test purpose.

## Assertions and control flow

- Use `@Test` for tests and traits.
- Use `#expect` for assertions that allow the test to continue.
- Use `#require` for prerequisites whose failure must stop the current test.
- Prefer exact thrown-error expectations when the particular error is part of the contract.
- Use confirmation APIs for callback or delegate behavior rather than hand-built counters and arbitrary delays.
- A confirmation checks its expected event count when its closure returns; it does not wait for future callbacks. Await the operation that delivers the event inside the closure, or use an appropriate async bridge for a completion-handler API. Do not mechanically replace an XCTest wait with a confirmation that returns before the event can occur.
- Record known failures with Swift Testing's known-issue support instead of silently disabling coverage.

## Concurrency

- Assume Swift Testing may run unit and integration tests concurrently and on arbitrary tasks. UI test mode runs serially on the main actor.
- Make tests independent by default.
- Use `.serialized` only when a suite has a real shared-state dependency that cannot reasonably be removed.
- Add `@MainActor` only when the system under test requires main-actor isolation.
- Prefer async test functions and structured concurrency over expectations combined with arbitrary sleeps.
- Inject clocks, services, identifier generators, and providers to make asynchronous behavior deterministic.

## Repetition

- Prefer parameterized tests when the same behavior is exercised with multiple inputs and expected outputs.
- Keep argument cases readable and give complex cases a small named model.
- Do not loop manually inside one test when individual parameterized cases would produce better failure reporting.

## Execution

- Prefer Xcode MCP for discovering and running the relevant test plan or test target.
- Use XcodeBuildMCP only when Xcode MCP is unavailable or fails to complete the workflow.
- Start with the smallest relevant test selection, then run the broader affected suite when risk justifies it.
- Report which tests ran and whether any relevant tests could not be executed.

Follow [Xcode MCP](../Xcode/MCP.md) for build and runtime verification.

Follow [Networking](../Networking.md#ownership-and-validation) for networking test boundaries and required evidence.

Consult Apple's [XCTest migration guidance](https://developer.apple.com/documentation/testing/migratingfromxctest) for suite lifecycle and asynchronous confirmations, and Xcode's current test-modernization skill for detailed migration patterns.

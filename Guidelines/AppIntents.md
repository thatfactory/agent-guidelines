# App Intents

Consider App Intents when a product wants people to perform a meaningful app action or find app content from a system surface. Start with the task and the surface it serves, such as a shortcut that adds an item or a Spotlight result that opens one. Match an Apple-defined schema where its semantics fit the product and the supported OS versions. Schemas give Siri and Apple Intelligence a common description of an action or entity. [App Intents](https://developer.apple.com/documentation/appintents) · [App schema domains](https://developer.apple.com/documentation/appintents/app-schema-domains)

Apply the implementation and verification steps below to the actions and surfaces the product chooses to offer. [Optional platform capabilities](Development.md#optional-platform-capabilities)

## Model the action and its data

- Give each intent one outcome, typed parameters and a result useful to the caller. Use an app enum for a fixed choice and an app entity with a query for records that can change. Return a value or entity when a later Shortcuts action can use it.
- Give persisted entities stable identifiers. Resolve saved identifiers against the active account and its current access rights. Handle deletion, ambiguity and unavailable data explicitly. Limit search results and exposed properties to content the person can access.
- Preserve intent type names, parameter contracts, entity identifiers and enum raw values across releases. Give every enum case a display representation. Test existing saved shortcuts after a migration and check spoken phrases separately when wording changes.
- Use an App Shortcut for a task people should discover without creating a shortcut first. Supply a recognizable localized title, image and supported invocation phrases using the application-name token. Verify extraction and display of titles, parameter summaries, dialogs and phrases in the built app. Follow [Localization](Localization.md) for the owning catalogs and translator context.

## Execute through the app’s existing boundaries

Route the intent through the same domain operation, permission checks and persistence owner that serve the app. Register dependencies for every host that can execute the intent or query, including a cold background launch. Keep UI navigation with the owning scene. Select supported execution modes for the task and check API availability on every participating target. [Configuring intent runtime behavior](https://developer.apple.com/documentation/appintents/configuring-the-runtime-behavior-of-your-app-intents)

Resolve missing input and disambiguation before committing changes. Request confirmation before a destructive action and propagate cancellation. A parameter request can restart execution, so place irreversible work after resolution and guard against duplicate effects. Return an actionable localized result or error.

Keep interactive snippet rendering free of side effects. The system can request a refresh repeatedly. Perform mutations in the action behind the control and verify that redrawing the snippet leaves the saved result unchanged.

## Siri tools

Check the [Siri AI Developer Preview](https://developer.apple.com/documentation/appintents/siri-ai-developer-preview) requirements for the OS, locale, device and distribution channel. A successful development run establishes behavior only in that environment. Preserve existing Shortcuts and Spotlight support when gating new traits for older systems.

- Use the matching primary-domain Siri schema when one exists. Reserve `@AppIntent(.tool)` for eligible actions that Siri can invoke independently of the visible screen. The 27.3 SDK exposes `ToolIntent` on iOS, macOS and visionOS. Check each participating target before adding conformance.
- Let Siri find saved entities through indexing or queries. Use a generable transient entity for values the person describes, such as a new draft. Validate generated fields before acting. Expose only needed properties, describe units and formats, and omit sensitive fields or restrict their visibility to the app.
- Describe the action, parameters and result in localized metadata. Add an app’s `Skills.skillsbundle` only when a task needs extra context about how actions work together. Keep these shipped resources separate from coding-agent instructions.
- After changing tools or metadata, build and inspect the Siri Integration Advisor or run `xcrun sirimetadataanalyzer <path-to-built-app>` with `--language` for each affected localization. Read and address the findings even when the command succeeds.

## Verify the promised system surface

Test the domain operation with deterministic data. Where available, use AppIntentsTesting against the installed app for parameter resolution, queries, execution and results. Then run the action from each system surface the change claims to support. In Shortcuts, inspect how people configure the action and use its output. For indexing or voice integration, check the intended item in Spotlight or invoke the phrase through Siri on a supported destination. [Apple’s App Intents validation workflow](https://developer.apple.com/videos/play/wwdc2026/240/)

Exercise a cold launch and the relevant failure path, such as a saved shortcut pointing to a deleted entity or a person cancelling a destructive request. Record the destination, OS, input, visible result and resulting app state. Identify any surface whose behavior still needs verification.

### Evaluate Siri behavior

For model-driven Siri tools, build [SiriEvaluations scenarios](https://developer.apple.com/documentation/sirievaluations/evaluating-your-apps-integration-with-siri) in a [UI test bundle](Testing/UnitTesting.md#ui-automation) using the app’s actual intents, parameters and entities. Check which action Siri chooses, the resolved values and the result. For a confirmation flow, expect execution on the confirming turn and verify cancellation leaves the data unchanged.

Evaluations drive Siri and can change app data. Run serially on an [authorized test device or Mac](Xcode/DeviceInteraction.md#select-the-environment) with Siri and Apple Intelligence ready, disposable fixtures and the app launched and indexed. Simulator runs cannot verify this integration. Inspect the current build’s per-scenario report alongside the resulting app state. Separate setup failures before grading from failed expectations, correct the cause and rerun affected scenarios.

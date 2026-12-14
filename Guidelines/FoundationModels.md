# Foundation Models

Use [Foundation Models](https://developer.apple.com/documentation/foundationmodels) when the product chooses a task that benefits from generation, such as suggesting tags for a draft. Define what an acceptable result looks like and how the person can finish the task when generation is unavailable. Follow [optional platform capabilities](Development.md#optional-platform-capabilities).

## Choose the model and protect the input

- Identify where inference runs and which data can leave the device. Check the selected model’s availability and language support at the point of use. For a remote model, verify the approved data flow, entitlements and usage limits. Never silently send an on-device request to a server as a fallback.
- Keep session instructions under the app’s control. Put user text, imported documents and retrieved content in the prompt or tool results. Minimize the information sent to the model and keep sensitive prompts, transcripts and results out of [logs](Logging.md). [Apple’s guidance on safe generation](https://developer.apple.com/documentation/foundationmodels/improving-the-safety-of-generative-model-output)

## Manage the session and its tools

- Scope a `LanguageModelSession` to one conversation and account. Allow one outstanding request per session. Cancel obsolete tasks, ignore late results and start a fresh session when the context must be discarded.
- Treat streamed updates as cumulative snapshots. Replace the displayed draft as each arrives and tolerate missing fields until generation finishes. For structured output, use a small `@Generable` type and validate the completed values against domain rules before committing anything. [Generating content](https://developer.apple.com/documentation/foundationmodels/generating-content-and-performing-tasks-with-foundation-models)
- Expose only the [tools](https://developer.apple.com/documentation/foundationmodels/tool) needed for the task. Validate arguments and enforce account access in the domain operation on every call. Require confirmation for destructive effects and guard against duplicate execution. A generated tool call conveys no user authorization. For actions offered to Siri, also follow [App Intents](AppIntents.md#siri-tools).

## Verify the feature

Use synthetic inputs with explicit success criteria. For a tag suggestion, check that each tag belongs to the allowed set and that the draft stays intact until the person accepts. Test validation and tool effects deterministically, including rejected arguments and cancellation. Exercise the selected model on a supported destination and record the model, OS, locale, observed result and any side effects.

Verify the unavailable path and relevant failures such as refusal or context exhaustion. Check that the person retains their work and can recover. Report simulated failures separately from live generation. If the destination cannot run the model, leave live verification open.

# Figma MCP

When a task uses Figma, read the project's design-system documentation first. Identify the target platform, component, state and appearance. Use the project's sources of truth for token ownership, approved assets and runtime behavior.

## Connect and verify

1. Reuse the client's existing Figma integration. For a new connection, follow [Figma's setup guide](https://help.figma.com/hc/en-us/articles/32132100833559-Get-started-with-the-Figma-MCP-server). Prefer the official plugin or add the remote HTTP server at `https://mcp.figma.com/mcp`. Sign in with an account that can access the file. Keep credentials out of the repository.
2. Check the tools exposed by the client. On the remote server, use `whoami` to verify the account, team and seat. Confirm file access with a small read using **Copy link to selection** on a frame or component. Follow the client's file-session instructions when present.
3. For live selection in a supported local client, enable the [desktop server](https://developers.figma.com/docs/figma-mcp-server/local-server-installation/) in Dev Mode and connect to `http://127.0.0.1:3845/mcp` while Figma is open. Use the remote server for canvas edits.

If access fails, check the link, account, file permissions and [current seat and rate limits](https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/). Reuse results for an unchanged selection. If blocked, identify what remains unverified and continue with available project evidence.

## Inspect the smallest relevant selection

- For a Design URL such as `/design/KEY/Name?node-id=12-34`, use file key `KEY` and node ID `12:34`. For a branch link, use the branch key. If the link targets a page or the result is too large, use `get_metadata` to locate the relevant child frame before requesting details.
- Use `get_design_context` for component descriptions, layout, variants and property bindings. Supply the target language and framework when supported. Check the included image or call `get_screenshot` for the same node. Treat generated web code as a visual reference.
- Use `get_variable_defs` for variable and style names. Check which property uses each name in the design context. Two roles can share a value in one mode and diverge in another.

## Reuse a token without Code Connect

1. Start with the semantic name bound to the property. For a button fill such as `color/control/primary/background`, search the project's token manifest, generated API and existing button styles for that role. Follow aliases and check the applicable modes and states.
2. Prefer the existing component or style that already applies the token. If implementing the style itself, use the verified semantic accessor, for example `AppColor.controlPrimaryBackground`. Avoid copying a resolved hex value, matching by color alone or guessing an accessor from spelling.
3. If the mapping is missing or conflicts with the design, report the specific role and mode. Follow the project's token update and generation process for an approved change. Keep generated output reproducible.

Code Connect can link Figma components to code. Check existing mappings with `get_code_connect_map` when useful. Resolving a variable through the project's token definitions requires no new component mapping.

## Translate and verify

Preserve native control behavior and accessibility. In SwiftUI, derive pressed appearance from `ButtonStyle.Configuration.isPressed`, disabled appearance from the enabled environment and focus from native focus state. Bind selection to application state. Keep visual-only variants out of the public API.

Use approved project assets and named system symbols. Keep temporary asset URLs out of runtime code. Compare the rendered result with the same design state using [visual verification before review](../Xcode/MCP.md#visual-verification-before-review).

## Other workflows

Consult [Figma's tool reference](https://developers.figma.com/docs/figma-mcp-server/tools-and-prompts/) for client and server availability. Search libraries with `search_design_system`, read design decisions in comments, inspect FigJam flows with `get_figjam` or consult Make resources for prototype behavior when relevant.

Keep implementation research read-only. When the task explicitly calls for it, the remote server can edit Design, FigJam and Slides, generate diagrams or capture supported web UI as editable layers. Confirm the destination and permissions before writing, uploading code or captures, or changing Code Connect mappings. Verify the affected content afterward.

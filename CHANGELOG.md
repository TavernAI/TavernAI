# TavernAI 2 Changelog
## [2.6.0] - 2026-12-31
### Added
* Added **message ranges for Virtual Chat sources**, allowing you to include or exclude specific in-world timeline intervals from each source chat.
  * Per-source **range mode**: **exclude** (full chat minus ranges) or **include** (only the selected ranges).
  * Range boundaries are based on **Ordering Formats** (ordering keys), with optional open-ended start/end.
  * Added a dedicated **Range editor** in the Virtual Chat UI.
* Added scripting access to Virtual Chat information through **`TAI.chat`**.
  * `TAI.chat.isVirtual` — whether the current chat is a Virtual Chat.
  * `TAI.chat.sources` — source chat list and per-source participation / context flags.
* Added Google AI model presets:
  * **Nano Banana 3** image generation, and updated **Nano Banana 2.1** presets.
  * **Gemini 4 Carbon / Hydrogen / Neon** and **Gemini Helium**.
* Added OpenAI model presets:
  * Text: **gpt-6.2-astra**, **gpt-6.3-astra**, **gpt-6.2-sol**.
  * Image: **gpt-image-2.6-sunburst** and **gpt-image-2.6-flare**.
* Moonshot (Kimi): added **Kimi K3.2 Flash** model preset (**kimi-k3.2-flash**).
* Added a **Messages per load** chat setting to control how many messages are fetched per **Load more** click (opening a chat still loads 50). The setting syncs between windows/tabs.
* Added **Up/Down message edge navigation buttons** in the chat header (next to the Connect button) to jump to the nearest off-screen message edge.
  * Can be disabled in **General Settings → Chat → Chat display**.

### Improved
* Improved OpenAI image generation by adding additional supported output resolutions.
* Virtual Chats: source chat chips now have compact, non-intrusive indicators for key per-source flags (append / include in context / ranges).
  * Indicators are hidden when the source chat is disabled.
  * "Include messages in context" was moved above "Add new messages to this chat", because context inclusion has higher priority for the user workflow and should be the first, most prominent toggle.
* Virtual Chats: message counter now reflects the **real total** message count of the Virtual Chat view (not just the currently loaded window).

## [2.5.3] - 2026-10-30
### Added
* Added **gpt-6.1-terra** for **OpenAI**.
* Added **kimi-k3.1-pro** and **kimi-k3.1-pro-highspeed** for **Moonshot**.
* Added a setting under **General Settings → MultiChat** for creating message swipes: inherit Virtual Ordering from the source message (default) or use the current ordering panel values.

### Improved
* Copying a message now preserves its **Virtual Ordering** data, which is used for **Virtual Chats**.

### Fixed
* Fixed **Activation Rules** rejecting whitespace-only patterns. Leading and trailing whitespace is now preserved exactly.
* Fixed empty replacement content being skipped in **Activation Rules**. Replacing matches with an empty string now correctly removes them in both AI generation and display.
* Fixed long error messages overflowing in **Media Tool History** — they now wrap correctly.

## [2.5.2] - 2026-10-17
### Added
* Added **Anthropic (Vertex AI)** — a new provider for connecting Claude models through Google Cloud Vertex AI.
* Added **gpt-6.1-sol** for **OpenAI**.
* Added **gemini-4-argon** for **GoogleAI**.
* Added **gemini-nano-banana-2.1** for **GoogleAI**.

### Improved
* For Google models, `thinking_level` and `thinking_budget` are now sent independently of `include_thoughts`, so thinking settings no longer disappear when showing thoughts is disabled.

### Fixed
* Fixed the Tauri window hanging on close after a page reload.

### Documentation
* Added the official **TAI Pack** format specification for exporting and importing.

## [2.5.1] - 2026-09-27
### Added
* Added **grok-4.7** for **xAI**.
* Added **claude-opus-5-5** for **Anthropic**.
* Added **gpt-6-luna** and **gpt-6-sol** for **OpenAI**.

### Improved
* When `security.allow_api_key_viewing` is enabled, saved provider credentials now remain hidden until explicitly revealed with the eye button.

### Fixed
* Fixed the API key displayed for viewing not refreshing when switching between presets that use the same provider. This only affected credential display when `security.allow_api_key_viewing` was enabled.
* Fixed the loading indicator appearing for the entire message while generating a content swipe. Other variants now remain visible during generation.

## [2.5.0] - 2026-09-19
### Added
* Added **ComfyUI** as a Media Tool image provider for image requests from chat and manual generation.
	* Import a workflow exported in ComfyUI's API JSON format, bind its prompt and image inputs, and select the image output nodes.
	* Supports positive and negative prompts, reference images, randomized seed bindings, and output count bindings, according to the configured workflow.
	* Includes connection testing, workflow compatibility checks, automatic saving, and a configurable execution timeout.
* Added **Media Tool generation history** for both chat-triggered and manual image generation.
	* Browse attempts from the current node or all nodes, filter successful and unsuccessful attempts, and change the date order.
	* Inspect prompts, references, generated images, errors, and generation times. Restore prompts and available references to the Generate tab.
	* Added named **Media Tool sessions** shared across nodes, with folders for organizing session history.
	* Added an **Output folder** setting for placing generated files in a selected folder in the Files library.
* Added the **Files library** for uploaded and generated files, with folders, search, file-type filters, previews, renaming, deletion, and reusable file markers.
* Added **Statistics** with 30-day, 90-day, and yearly views of personal activity.
	* Shows the most active Cards, chats, models, and providers, with dates grouped according to the configured time zone.
* Added **Google Vertex AI** with service-account JSON authentication, project and location settings, Gemini text generation, image and document input, and image generation through Media Tools.
* Added **GPT Image 2.5 Sunburst** and **GPT Image 2.5 Flare** to OpenAI Media Tools.
* Added **Favorite** stars for individual message content variants.
* Added **Cut / Paste** to library context menus for moving individual items or a selection.
* Added show/hide controls for provider API keys and secret connection fields. Viewing saved credentials requires `security.allow_api_key_viewing` in the server configuration and remains disabled by default.

### Improved
* Added image thumbnails to the Files library, including background thumbnail generation for existing images.
* Added loading of older messages in Virtual Chats.
* Added confirmation before duplicating a chat message.
* Added a shutdown dialog with a **Force quit** option when the desktop app takes longer to close.
* Improved Media Tool controls, output-folder selection, preset ordering, and scrolling.

### Fixed
* Fixed normal desktop shutdowns being recorded as backend crashes. Existing session records marked `ServerCrash` are reset to `Unknown` once during the update.
* Fixed generation failures being reported as user cancellations when the user had not cancelled the request.
* Fixed light theme colors in affected controls.
* Fixed built-in Card Preset scripts being treated as unapproved imported scripts.
* Fixed full embedded image base64 data appearing in Media Tool logs and request records.

## [2.4.2] - 2026-09-04
### Added
* Added request storage controls for Google AI text and image generation.
* Added support for Gemini 3.8 Flash.
* Added support for GLM-5.3-Flash.
* Added support for Claude Fable 5.1.
* Added support for GPT-6 Astra.

## [2.4.1] - 2026-08-28
### Fixed
* Fixed a database migration error that could prevent TavernAI from starting after upgrading from older versions to 2.4.0.

## [2.4.0] - 2026-08-23
### Added
* Added **Media Tools**, allowing the AI to request image generation as part of its reply
  * Added image generation tools for **Google AI**, **OpenAI**, **xAI**, and **NovelAI**.
  * Added a Media Tool node to Prompt Manager, with independent provider connections, instruction prompts, image references, provider limits, and automatic instruction updates.
  * Added tool execution markers to chat messages, with generating and failed states followed by generated images after successful execution.
  * Added an image generation workspace for each Media Tool node, with independent prompts, references, recent results, and result clearing for manual generation and regeneration.
* Added **Global Cards**, reusable Card collections that are available across chats
  * Global Cards use presets, can be switched from the Chat Cards panel, and keep each Card enabled or disabled separately.
* Added the **Card Preset catalog** for adding ready-made Cards directly to Chat Cards or Global Cards
  * Added built-in presets for Google AI, OpenAI, xAI, and NovelAI image generation.
  * Added presets for AI speaker selection, output trimming, hiding tagged text from AI context, and hiding tagged text from the rendered chat.
* Added **prompt caching controls** for **OpenAI**, **Anthropic**, **xAI**, and **Google AI**
  * Added cache read and, where reported by the provider, write usage to chat generation controls and request details.
  * Added cache breakpoint visualization to the Final Prompt viewer.
* Added direct **document attachments** for compatible Anthropic, OpenAI, OpenRouter, and Google AI models, with provider-specific format and size validation.
* Added file preview and download for chat attachments, plus a dedicated image viewer with image metadata.
* Added optional library subtitles for Cards, Chat Presets, and MultiChat Projects.
* Added model presets for **GLM-5.3**.
* Added **DeepSeek V4 Flash Vision Experimental** (`deepseek-v4-flash-vision-exp`) with image input support.

### Improved
* Improved attachment controls so available file types and limits follow the selected provider and model capabilities.
* Improved provider endpoint handling so image APIs can use a different base address from text generation APIs.
* Improved maintenance cleanup for generated files and expired tool execution data.
* Improved log readability by truncating embedded base64 data, including base64 nested inside JSON and image generation logs.
* Improved library rows and narrow side panels so names, subtitles, counters, and action buttons remain readable at smaller widths.
* Improved Nano Banana model display names.

### Fixed
* Fixed Google AI thought signatures being sent back when they should not be included.
* Fixed Virtual Chat and shared-message covers reverting to default images after switching MultiChat Projects.
* Fixed preset dropdowns being covered by adjacent right-side panels.
## [2.3.2] - 2026-08-14

### Added
* Added Grok 4.6 support for the xAI provider.
* Added Gemini 3.7 Flash support for the Google AI provider.
* Added local GGUF inference support for models using `<|turn>...<turn|>` chat templates, including Gemma 4-style models.
* Added native backend details to error messages when local GGUF models fail to load.

### Changed
* Updated local GGUF inference to LLamaSharp 0.27.0.

### Removed
* Removed outdated `grok-4.3-latest` and `grok-latest` aliases from the xAI model list.

## [2.3.1] - 2026-07-29

### Added
* Added Claude-Opus-5 model for Anthropic AI provider.

### Fixed
* Fixed an issue where swiping in virtual chats could briefly show an older version of an edited message.

## [2.3.0] - 2026-07-24

 ### Added
* Added the **Multichat system** for running one story through several separate chat histories
  * Added **MultiChat Projects** for organizing regular chats and Virtual Chats without merging or moving their original histories.
  * Added **Virtual Chats**, live combined views built from selected source chats. Each source can be configured for message display, AI context, new message targets, and message actions.
  * Added **Ordering Formats** for placing messages in in-world order using dates, chapters, scenes, turns, fictional calendars, or custom sequences. Ordering values can be managed at project or chat level and are stored with each new message.
  * Added the **Timeline**, with one lane per source chat, selectable scales, elapsed gaps, message previews, and an Unplaced section for messages without valid ordering data.
  * Added **shared messages**. One message can belong to several chats while keeping an independent position and branch structure in each chat.
* Added **Nano Banana image generation** through Google AI
* Added Google AI models: **Gemini 3.6 Flash** and **Gemini 3.5 Flash-Lite**.

### Improved
* Improved AI provider presets: AI Model Settings, Chat Sequencer, Message Structure, and AutoSave selections are now stored separately for each provider.
* Improved synchronization of AI provider settings between app windows. Preset selection remains local, while Apply and AutoSave follow the **Sync AI Provider Settings** option.

### Fixed
* Fixed system instructions being sent to providers that do not support them.
* Fixed Anthropic reasoning settings for adaptive, manual, disabled, and legacy budget modes.
* Fixed re-adding a card after it had been removed from a chat.
* Fixed duplicated library entries appearing in reverse order inside folders.
* Fixed Prompt Manager export dialogs being covered by right-side panels when opened from the left panel.

## [2.2.3] - 2026-07-17

### Added
* Added Kimi-3 model for Moonshot AI provider.

## [2.2.2] - 2026-07-12

### Added
* Added xAI Grok 4.5.
* Added provider icons for LM Studio and NovelAI.

### Changed
* Updated the character heuristic tokenizer from approximately 4 to 3 characters per token.

### Fixed
* Fixed `StatEvent` token tracking when providers omit input or output token usage, using tokenizer-based estimates as a fallback.

## [2.2.1] - 2026-07-09

### Added
* Added new OpenAI models of the GPT-5.6 family:
  * gpt-5.6 for GPT-5.6 Sol
  * gpt-5.6-terra for GPT-5.6 Terra
  * gpt-5.6-luna for GPT-5.6 Luna
 
## [2.2.0] - 2026-07-08

### Added
* Added the NovelAI provider.
  * Supports native generation and native streaming.
  * Supports OpenAI-compatible endpoints: Chat Completions and Text Completions.
  * Added NovelAI model templates: Xialong, GLM-4.6, Erato, Kayra.
  * Added NovelAI tokenizers, including NerdStash and NerdStash v2.

* Added the LM Studio provider.
  * Supports Chat Completions and Text Completions.
  * Added support for LM Studio vision models for image input.

* Added message counters in chat.
  * The counter can be hidden.
  * Message numbers can be shown under the avatar or next to the timestamp.

### Improved
* Improved token counting for Chat Completions: the structural overhead of response formatting is now included.
* Improved database migrations: old auto-backup files are now cleaned up during migration.

### Fixed
* Fixed handling of empty KoboldCPP responses: TavernAI now shows a clear error instead of an unclear failure.
* Fixed overlapping locale strings in model settings.

## [2.1.6] - 2026-07-01

### Fixed
* Custom provider identity is now preserved for generated message metadata and statistics.
* Fixed Response Record saving for Custom/OpenAI-compatible streaming providers when the API does not return usage metadata.
 
## [2.1.5] - 2026-07-01

### Changed
* Improve updater presentation and update handling.

## [2.1.4] - 2026-07-01

### Fixed
* Fix Custom Provider generation settings not being applied.

## [2.1.3] - 2026-06-30

### Added
* Added a native tokenizer for the LocalLLM provider
 
## [2.1.2] - 2026-06-28

### Fixed
* Fixed Chat Sequencer role message structures not being applied when saved from the UI. Prefixes and suffixes now deserialize correctly from saved settings, preventing duplicate role placeholder ID errors during prompt assembly.

## [2.1.1] - 2026-06-28

### Fixed
* Fixed LocalLLM crashes when using the CPU backend for LLMs on Linux.

## [2.1.0] - 2026-06-28

### Added
* Added local AI model execution through built-in engines.
* Added support for CPU, CUDA, and Vulkan backends.
* Added x.AI provider support.
* Added z.AI / GLM provider support.
* Added AIHorde provider support.
* Added Moonshot / Kimi provider support.
* Added support for loading available models directly from AI providers.
* Added a native updater available from the application interface.
* Added the ability to duplicate Prompt Managers into libraries.
* Added the ability to duplicate prompts inside a Prompt Manager.

### Changed
* Merged Standard and Pro editions into a single public version.
* All previously separated features are now available in one public build.

## [2.0.3] - 2026-06-25

### Added
* Added PM Script access to current chat cards via `TAI.chat.getChatCards()`.
* Added `chatCardId` support to generation `cardOverrides`, allowing scripts to target the exact ChatCard entry in the current chat instead of only the shared library Card ID.

### Changed
* Generation card overrides now resolve by `chatCardId` first, then fall back to `cardId` for backwards compatibility.
 
## [2.0.2] - 2026-06-19

### Added
* Custom provider Chat Completions endpoints now support image recognition.
* KoboldCPP OpenAI-compatible Chat Completions endpoints now support image recognition.

### Changed
* Attachment capability settings are now defined at the model and endpoint level instead of only at the provider level.

### Fixed
* Fixed an issue where the Custom provider always required an API key.

## [2.0.1] - 2026-06-19

### Added
* Added Chinese (Simplified) localization. @GhostXia

### Fixed
* Fixed selector rendering on Linux WebKitGTK.
* Fixed a library drag-and-drop issue on Linux WebKitGTK.
* Fixed a startup crash affecting some Linux versions.
* Minor fixes and improvements.

## [2.0.0] - 2026-06-16
Initial release.

# VIKSHANA – AI Architecture

## Overview
VIKSHANA uses a provider-independent AI abstraction layer located in `functions/vikshana_function/ai/`:
- `ai/core/ai-config.js`: Reads `AI_PROVIDER`, `AI_FALLBACK_PROVIDER`, `OLLAMA_BASE_URL`, `OLLAMA_MODEL`, `GEMINI_API_KEY`, `GEMINI_MODEL`.
- `ai/providers/ollama.provider.js`: Connects to local Ollama (`/api/chat`, `/api/tags`).
- `ai/providers/gemini.provider.js`: Connects to Google Gemini via `@google/genai`.
- `ai/core/ai-manager.js`: Routes requests according to `OLLAMA`, `GEMINI`, or `AUTO` mode.
- `ai/services/ai.service.js`: Normalizes responses and strips internal reasoning blocks (`<think>...</think>`).

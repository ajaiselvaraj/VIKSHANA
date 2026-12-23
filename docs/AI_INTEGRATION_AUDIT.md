# VIKSHANA – AI Integration Audit

## Current AI Implementation
- **Primary Client**: `functions/vikshana_function/services/glmClient.js`
  - Uses `axios` to POST to `process.env.GLM_ENDPOINT` with `GLM_MODEL` and `GLM_API_KEY` / `CATALYST_TOKEN`.
  - Includes `stripReasoning(text)` to remove `<think>...</think>` and `<|thinking|>...<|/thinking|>` blocks.
  - Exposes `generate(messages, options)` returning `{ content, model, usage, tool_calls }`.
- **Streaming Client**: `functions/vikshana_function/services/glmStreamClient.js`
  - Streams SSE chunks from GLM.
- **Consumers**:
  - `LLMService.js`
  - `CopilotService.js`
  - `QuickMLService.js` / `QuickMLRAGClient.js`
  - `FIRIntelligenceService.js`
  - `TextToSQLService.js`
  - `ExplainableAIService.js`
  - `agents/` (`EvidenceAgent.js`, `PlannerAgent.js`, `RelationshipAgent.js`, `ReportAgent.js`)

## Migration Requirements
- Replace GLM HTTP calls with a unified `AIManager` supporting:
  1. **Local Ollama** (`OLLAMA_BASE_URL=http://localhost:11434`, `OLLAMA_MODEL=qwen3.5:9b`)
  2. **Google Gemini** (`GEMINI_API_KEY`, `GEMINI_MODEL=gemini-2.5-flash`)
  3. **AUTO mode** (`AI_PROVIDER=ollama`, `AI_FALLBACK_PROVIDER=gemini`)
- Preserve `stripReasoning()`, tool-calling / JSON output normalization, and streaming support.

# VIKSHANA – AI Migration

## Summary
- Removed Zoho Catalyst QuickML GLM HTTP calls from `functions/vikshana_function/services/glmClient.js`.
- `glmClient.js` now delegates to `ai/services/ai.service.js` so all existing agents and services (`LLMService`, `CopilotService`, `FIRIntelligenceService`, `TextToSQLService`, etc.) work without modification.
- Added `supabase/functions/ai-chat/index.ts` for serverless Gemini inference via Supabase Edge Functions.

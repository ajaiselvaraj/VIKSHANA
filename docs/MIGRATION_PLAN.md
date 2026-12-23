# VIKSHANA – Migration Plan

## Migration Strategy
1. **Phase 1 – Audit**: Document existing Catalyst, Data Store, Auth, Storage, and GLM dependencies.
2. **Phase 2 – Target Architecture**:
   - **Frontend**: React 19 + TypeScript/JS + `@supabase/supabase-js`
   - **Backend**: Express.js API + Supabase PostgreSQL + Supabase Auth + Supabase Storage + Supabase Edge Functions (Deno/TS)
   - **AI Layer**: Provider-independent AI Abstraction Layer (`OLLAMA` | `GEMINI` | `AUTO`)
3. **Phase 3 – Catalyst Removal**:
   - Remove `zcatalyst-sdk-node`, `zcatalyst-cli-plugin-react`, `catalyst.json`, `catalyst-user-rules.json`, `catalystWebSDK.js`, `src/lib/catalyst.js`.
4. **Phase 4 – Supabase Implementation**:
   - Create `supabase/migrations/001_initial_schema.sql` with all tables, FKs, indexes, and RLS policies.
   - Create `supabase/functions/` for Edge Functions (`ai-chat`, `health`).
   - Replace `datastoreClient.js` with Supabase PostgreSQL client (`@supabase/supabase-js`).
   - Replace `AttachmentService.js` file store calls with Supabase Storage.
5. **Phase 5 – AI Architecture (Ollama + Gemini)**:
   - Implement `AIProvider` interface, `OllamaProvider` (`http://localhost:11434`, default `qwen3.5:9b`), `GeminiProvider` (`@google/genai`), `AIManager` with `OLLAMA`, `GEMINI`, `AUTO` modes.
   - Wire `glmClient.js` / `glmStreamClient.js` / `LLMService.js` to use `AIManager` while preserving all existing method signatures and business logic.
6. **Phase 6 – Environment & Security**:
   - Create `.env.example` at root, `react-app/.env.example`, and `functions/vikshana_function/.env.example`.
   - Update `.gitignore` to exclude all `.env` files and secrets.
7. **Phase 7 – Testing, Documentation & GitHub Push**:
   - Run backend unit tests, AI provider tests, and frontend build/tests.
   - Update `README.md` and `docs/`.
   - Push to `https://github.com/ajaiselvaraj/VIKSHANA.git`.

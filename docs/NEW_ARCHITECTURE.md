# VIKSHANA – New Architecture

## Target Stack
- **Frontend**: React 19 (`react-app/`) + `@supabase/supabase-js`
- **Backend**: Node.js / Express (`functions/vikshana_function/`) + Supabase Edge Functions (`supabase/functions/`)
- **Database**: Supabase PostgreSQL (`supabase/migrations/001_initial_schema.sql`) with Row Level Security (RLS)
- **Authentication**: Supabase Auth
- **Storage**: Supabase Storage
- **AI Layer**: Provider-independent `AIManager` supporting Local Ollama (`qwen3.5:9b`) and Google Gemini (`gemini-2.5-flash`) with `OLLAMA`, `GEMINI`, and `AUTO` modes.

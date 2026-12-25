# VIKSHANA – Investigation & Intelligence Platform

VIKSHANA is an AI-powered investigation, case management, and crime intelligence platform powered by **React**, **Supabase** (PostgreSQL, Auth, Storage, Edge Functions), **Local Ollama**, and **Google Gemini**.

---

## Technology Stack

- **Frontend**: React 19, React Router v7, Axios, Recharts, Leaflet, Mermaid, `@xyflow/react`, `react-force-graph-2d` (`react-app/`)
- **Backend**: Node.js + Express (`functions/vikshana_function/`)
- **Database, Auth & Storage**: Supabase PostgreSQL, Supabase Auth, Supabase Storage, Supabase Edge Functions (`supabase/`)
- **AI Inference**:
  - **Local Ollama** (`http://localhost:11434`, default `qwen3.5:9b`)
  - **Google Gemini** (`@google/genai`, default `gemini-2.5-flash`)
  - **AUTO mode** (prefers local Ollama, falls back to Gemini)
- **ML Pipeline**: Python Foresight crime forecasting & spatial clustering (`ml_pipeline/`)

---

## Project Structure

```text
VIKSHANA/
├── react-app/                  # React frontend (deployable to Vercel)
├── functions/vikshana_function/# Express backend & dual-AI abstraction layer
│   └── ai/                     # Ollama, Gemini, AIManager, AIService
├── supabase/
│   ├── migrations/             # PostgreSQL schema & RLS policies
│   └── functions/              # Deno Edge Functions (ai-chat, health)
├── ml_pipeline/                # Python ML forecasting service
└── docs/                       # Architecture, schema, AI & testing docs
```

---

## Local Development Setup

### 1. Supabase Setup
1. Create a project on [Supabase](https://supabase.com).
2. Run `supabase/migrations/001_initial_schema.sql` in the Supabase SQL Editor.
3. (Optional) Deploy Edge Functions in `supabase/functions/` (`ai-chat`, `health`).

### 2. Environment Variables
Copy the `.env.example` files and fill in your credentials:
- Root: `.env.example`
- Backend: `functions/vikshana_function/.env.example` → `.env`
- Frontend: `react-app/.env.example` → `.env`

Key variables:
```env
SUPABASE_URL=
SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=

GEMINI_API_KEY=
GEMINI_MODEL=gemini-2.5-flash

OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=qwen3.5:9b

AI_PROVIDER=ollama          # ollama | gemini | auto
AI_FALLBACK_PROVIDER=gemini
```

### 3. Local Ollama Setup
```bash
ollama pull qwen3.5:9b
ollama serve
```

### 4. Run Backend & Frontend
```bash
# Backend
cd functions/vikshana_function
npm install
node server.js

# Frontend (in a new terminal)
cd react-app
npm install
npm start
```

---

## Production Deployment (Vercel)
1. Import this repository in Vercel with **Root Directory** set to `react-app`.
2. Add `REACT_APP_SUPABASE_URL`, `REACT_APP_SUPABASE_ANON_KEY`, and `REACT_APP_API_URL` in Vercel Environment Variables.
3. For remote deployments, set `AI_PROVIDER=gemini` on your backend/Edge Functions (since `localhost:11434` is only reachable locally).

---

## Documentation
See `docs/` for detailed guides:
- `docs/NEW_ARCHITECTURE.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/AI_ARCHITECTURE.md`
- `docs/AI_PROVIDER_CONFIGURATION.md`
- `docs/TESTING_REPORT.md`

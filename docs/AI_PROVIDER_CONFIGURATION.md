# VIKSHANA – AI Provider Configuration

## Environment Variables
```env
AI_PROVIDER=ollama          # ollama | gemini | auto
AI_FALLBACK_PROVIDER=gemini # used when AI_PROVIDER=auto

OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=qwen3.5:9b

GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-2.5-flash
```

## Modes
1. `ollama`: Uses local Ollama only. Fails clearly if Ollama is unreachable.
2. `gemini`: Uses Google Gemini only. Requires `GEMINI_API_KEY` on the server.
3. `auto`: Prefers local Ollama; falls back to Gemini if Ollama is unavailable.

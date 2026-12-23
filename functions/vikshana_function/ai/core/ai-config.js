/**
 * AI Configuration
 * Reads provider settings from environment variables.
 */
function getAIConfig() {
    return {
        provider: (process.env.AI_PROVIDER || 'ollama').toLowerCase(), // 'ollama' | 'gemini' | 'auto'
        fallbackProvider: (process.env.AI_FALLBACK_PROVIDER || 'gemini').toLowerCase(),
        ollama: {
            baseUrl: process.env.OLLAMA_BASE_URL || 'http://localhost:11434',
            model: process.env.OLLAMA_MODEL || 'qwen3.5:9b',
            timeoutMs: parseInt(process.env.OLLAMA_TIMEOUT_MS || '60000', 10),
        },
        gemini: {
            apiKey: process.env.GEMINI_API_KEY || '',
            model: process.env.GEMINI_MODEL || 'gemini-2.5-flash',
            timeoutMs: parseInt(process.env.GEMINI_TIMEOUT_MS || '30000', 10),
        },
    };
}

module.exports = { getAIConfig };

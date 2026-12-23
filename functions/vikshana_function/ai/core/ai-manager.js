const { getAIConfig } = require('./ai-config');
const OllamaProvider = require('../providers/ollama.provider');
const GeminiProvider = require('../providers/gemini.provider');

class AIManager {
    constructor() {
        this.refreshConfig();
    }

    refreshConfig() {
        const config = getAIConfig();
        this.mode = config.provider; // 'ollama' | 'gemini' | 'auto'
        this.fallbackProviderName = config.fallbackProvider;
        this.providers = {
            ollama: new OllamaProvider(config.ollama),
            gemini: new GeminiProvider(config.gemini),
        };
    }

    getProvider(name) {
        return this.providers[name] || null;
    }

    async getStatus() {
        this.refreshConfig();
        const [ollamaStatus, geminiStatus] = await Promise.all([
            this.providers.ollama.checkConnection(),
            this.providers.gemini.checkConnection(),
        ]);
        return {
            mode: this.mode,
            fallback: this.fallbackProviderName,
            providers: {
                ollama: ollamaStatus,
                gemini: geminiStatus,
            },
        };
    }

    async generate(messages, options = {}) {
        this.refreshConfig();
        const requestedProvider = (options.provider || this.mode).toLowerCase();

        if (requestedProvider === 'ollama') {
            return await this.providers.ollama.generateResponse(messages, options);
        }

        if (requestedProvider === 'gemini') {
            return await this.providers.gemini.generateResponse(messages, options);
        }

        if (requestedProvider === 'auto') {
            try {
                return await this.providers.ollama.generateResponse(messages, options);
            } catch (ollamaErr) {
                console.warn(`[AIManager] Ollama unavailable (${ollamaErr.message}), falling back to ${this.fallbackProviderName}`);
                const fallback = this.providers[this.fallbackProviderName];
                if (!fallback) {
                    throw ollamaErr;
                }
                return await fallback.generateResponse(messages, options);
            }
        }

        throw new Error(`Unsupported AI_PROVIDER mode: ${requestedProvider}`);
    }
}

module.exports = new AIManager();

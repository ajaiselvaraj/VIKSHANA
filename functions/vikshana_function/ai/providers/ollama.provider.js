const axios = require('axios');

class OllamaProvider {
    constructor(config) {
        this.name = 'ollama';
        this.baseUrl = (config.baseUrl || 'http://localhost:11434').replace(/\/+$/, '');
        this.defaultModel = config.model || 'qwen3.5:9b';
        this.timeoutMs = config.timeoutMs || 60000;
    }

    async checkConnection() {
        try {
            const resp = await axios.get(`${this.baseUrl}/api/tags`, { timeout: 5000 });
            const models = (resp.data?.models || []).map((m) => m.name);
            return { ok: true, provider: this.name, baseUrl: this.baseUrl, models };
        } catch (err) {
            return { ok: false, provider: this.name, baseUrl: this.baseUrl, error: err.message };
        }
    }

    async getAvailableModels() {
        const status = await this.checkConnection();
        return status.ok ? status.models : [];
    }

    async generateResponse(messages, options = {}) {
        const model = options.model || this.defaultModel;
        const temperature = options.temperature ?? 0.1;
        const timeout = options.timeoutMs || this.timeoutMs;

        const payload = {
            model,
            messages: messages.map((m) => ({ role: m.role, content: m.content || ' ' })),
            stream: false,
            options: {
                temperature,
            },
        };

        try {
            const resp = await axios.post(`${this.baseUrl}/api/chat`, payload, { timeout });
            const content = resp.data?.message?.content || '';
            return {
                content,
                model,
                provider: this.name,
                usage: {
                    prompt_tokens: resp.data?.prompt_eval_count || 0,
                    completion_tokens: resp.data?.eval_count || 0,
                    total_tokens: (resp.data?.prompt_eval_count || 0) + (resp.data?.eval_count || 0),
                },
            };
        } catch (err) {
            if (err.code === 'ECONNREFUSED') {
                throw new Error(`Ollama is not running at ${this.baseUrl}. Start Ollama or switch AI_PROVIDER.`);
            }
            if (err.code === 'ECONNABORTED') {
                throw new Error(`Ollama request timed out after ${timeout}ms.`);
            }
            throw new Error(`Ollama error: ${err.response?.data?.error || err.message}`);
        }
    }
}

module.exports = OllamaProvider;

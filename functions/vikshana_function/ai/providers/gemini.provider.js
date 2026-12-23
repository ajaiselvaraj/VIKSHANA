const { GoogleGenAI } = require('@google/genai');

class GeminiProvider {
    constructor(config) {
        this.name = 'gemini';
        this.apiKey = config.apiKey || '';
        this.defaultModel = config.model || 'gemini-2.5-flash';
        this.timeoutMs = config.timeoutMs || 30000;
        this.client = this.apiKey ? new GoogleGenAI({ apiKey: this.apiKey }) : null;
    }

    async checkConnection() {
        if (!this.apiKey || !this.client) {
            return { ok: false, provider: this.name, error: 'GEMINI_API_KEY is not configured.' };
        }
        return { ok: true, provider: this.name, model: this.defaultModel };
    }

    async getAvailableModels() {
        return ['gemini-2.5-flash', 'gemini-2.5-pro', 'gemini-2.0-flash'];
    }

    async generateResponse(messages, options = {}) {
        if (!this.client) {
            throw new Error('Gemini API key is not configured (GEMINI_API_KEY).');
        }

        const model = options.model || this.defaultModel;
        const systemMessages = messages.filter((m) => m.role === 'system').map((m) => m.content).join('\n\n');
        const contents = messages
            .filter((m) => m.role !== 'system')
            .map((m) => ({
                role: m.role === 'assistant' ? 'model' : 'user',
                parts: [{ text: m.content || ' ' }],
            }));

        const config = {
            temperature: options.temperature ?? 0.1,
            maxOutputTokens: options.maxTokens || 8192,
        };
        if (systemMessages) {
            config.systemInstruction = systemMessages;
        }

        try {
            const response = await this.client.models.generateContent({
                model,
                contents,
                config,
            });
            const text = response.text || '';
            return {
                content: text,
                model,
                provider: this.name,
                usage: {
                    prompt_tokens: response.usageMetadata?.promptTokenCount || 0,
                    completion_tokens: response.usageMetadata?.candidatesTokenCount || 0,
                    total_tokens: response.usageMetadata?.totalTokenCount || 0,
                },
            };
        } catch (err) {
            throw new Error(`Gemini error: ${err.message}`);
        }
    }
}

module.exports = GeminiProvider;

const aiService = require('../ai/services/ai.service');

/**
 * Legacy GLMClient compatibility wrapper.
 * Routes all AI requests through the provider-independent AIService (Ollama / Gemini / AUTO).
 */
class GLMClient {
    async generate(messages, options = {}) {
        return await aiService.generate(messages, options);
    }

    async getStatus() {
        return await aiService.getStatus();
    }
}

module.exports = new GLMClient();

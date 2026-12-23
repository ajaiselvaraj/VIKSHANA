const aiManager = require('../core/ai-manager');

function stripReasoning(text) {
    if (!text) return text;
    let cleaned = text;
    const thinkEndIdx = cleaned.toLowerCase().indexOf('</think>');
    if (thinkEndIdx !== -1) cleaned = cleaned.slice(thinkEndIdx + 8);
    const thinkingEndIdx = cleaned.indexOf('<|/thinking|>');
    if (thinkingEndIdx !== -1) cleaned = cleaned.slice(thinkingEndIdx + 13);
    cleaned = cleaned.replace(/<think>[\s\S]*?<\/think>/gi, '');
    cleaned = cleaned.replace(/<\|thinking\|>[\s\S]*?<\|\/thinking\|>/gi, '');
    cleaned = cleaned.replace(/^```json\n?/, '').replace(/```$/, '');
    return cleaned.trim();
}

class AIService {
    async generate(messages, options = {}) {
        const result = await aiManager.generate(messages, options);
        return {
            ...result,
            content: stripReasoning(result.content),
        };
    }

    async getStatus() {
        return await aiManager.getStatus();
    }
}

module.exports = new AIService();

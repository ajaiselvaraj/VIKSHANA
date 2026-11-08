const React = require('react');

module.exports = function ReactMarkdown({ children }) {
    return React.createElement('div', { 'data-testid': 'markdown' }, children);
};

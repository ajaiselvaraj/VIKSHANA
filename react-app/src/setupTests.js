// jest-dom adds custom jest matchers for asserting on DOM nodes.
// allows you to do things like:
// expect(element).toHaveTextContent(/react/i)
// learn more: https://github.com/testing-library/jest-dom
import '@testing-library/jest-dom';
import { TextEncoder, TextDecoder } from 'util';

global.TextEncoder = TextEncoder;
global.TextDecoder = TextDecoder;

import ReactDOM from 'react-dom';
import { createRoot } from 'react-dom/client';

if (!ReactDOM.render) {
    const roots = new WeakMap();
    ReactDOM.render = (element, container) => {
        let root = roots.get(container);
        if (!root) {
            root = createRoot(container);
            roots.set(container, root);
        }
        root.render(element);
    };
    ReactDOM.unmountComponentAtNode = (container) => {
        const root = roots.get(container);
        if (root) {
            root.unmount();
            roots.delete(container);
            return true;
        }
        return false;
    };
}

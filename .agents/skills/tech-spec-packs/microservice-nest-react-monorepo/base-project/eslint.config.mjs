import baseConfig from '@packages/eslint-config/base.js';

/** @type {import('eslint').Linter.Config[]} */
export default [{ ignores: ['design/**'] }, ...baseConfig];

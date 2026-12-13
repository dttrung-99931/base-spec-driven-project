import reactConfig from '@packages/eslint-config/react.js';

/** @type {import('eslint').Linter.Config[]} */
export default [
  ...reactConfig,
  { ignores: ['dist/**'] },
  {
    files: ['**/atoms/**/*.{ts,tsx}'],
    rules: {
      // Atoms often export variants helpers alongside components.
      'react-refresh/only-export-components': 'off',
    },
  },
];

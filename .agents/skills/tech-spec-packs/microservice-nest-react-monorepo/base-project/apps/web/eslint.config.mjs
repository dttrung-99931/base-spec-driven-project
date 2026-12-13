import reactConfig from '@packages/eslint-config/react.js';

/** @type {import('eslint').Linter.Config[]} */
export default [
  ...reactConfig,
  {
    ignores: ['dist/**', 'src/routeTree.gen.ts'],
  },
];

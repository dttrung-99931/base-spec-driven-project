import js from '@eslint/js';
import eslintConfigPrettier from 'eslint-config-prettier';
import importX from 'eslint-plugin-import-x';
import globals from 'globals';
import tseslint from 'typescript-eslint';

/** @type {import('eslint').Linter.Config[]} */
export default [
  {
    ignores: [
      '**/dist/**',
      '**/coverage/**',
      '**/generated/**',
      '**/node_modules/**',
      '**/.turbo/**',
      '**/tools/generators/service/**',
      '**/src/generated/**',
    ],
  },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  eslintConfigPrettier,
  {
    files: ['**/*.{ts,tsx,js,mjs,cjs}'],
    languageOptions: {
      globals: {
        ...globals.node,
        ...globals.jest,
      },
    },
    plugins: {
      'import-x': importX,
    },
    rules: {
      '@typescript-eslint/no-unused-vars': [
        'error',
        { argsIgnorePattern: '^_', varsIgnorePattern: '^_' },
      ],
      // Nest DI needs runtime class imports for constructor param metadata.
      '@typescript-eslint/consistent-type-imports': 'off',
      'no-console': 'error',
    },
  },
  {
    files: ['apps/**/*.{ts,tsx}'],
    rules: {
      'import-x/no-restricted-paths': [
        'error',
        {
          zones: [
            {
              target: './apps/gateway',
              from: './apps/iam-service',
              message:
                'Apps must not import other apps. Use packages/contracts or packages/api-types.',
            },
            {
              target: './apps/gateway',
              from: './apps/merchant-service',
              message:
                'Apps must not import other apps. Use packages/contracts or packages/api-types.',
            },
            {
              target: './apps/gateway',
              from: './apps/web',
              message: 'Apps must not import other apps.',
            },
            {
              target: './apps/iam-service',
              from: './apps/gateway',
              message: 'Apps must not import other apps. Use packages/contracts.',
            },
            {
              target: './apps/iam-service',
              from: './apps/merchant-service',
              message: 'Apps must not import other apps. Use packages/contracts.',
            },
            {
              target: './apps/iam-service',
              from: './apps/web',
              message: 'Apps must not import other apps.',
            },
            {
              target: './apps/merchant-service',
              from: './apps/gateway',
              message: 'Apps must not import other apps. Use packages/contracts.',
            },
            {
              target: './apps/merchant-service',
              from: './apps/iam-service',
              message: 'Apps must not import other apps. Use packages/contracts.',
            },
            {
              target: './apps/merchant-service',
              from: './apps/web',
              message: 'Apps must not import other apps.',
            },
            {
              target: './apps/web',
              from: './apps/gateway',
              message:
                'Web must not import backend apps. Use packages/api-types and the gateway REST API.',
            },
            {
              target: './apps/web',
              from: './apps/iam-service',
              message:
                'Web must not import backend apps. Use packages/api-types and the gateway REST API.',
            },
            {
              target: './apps/web',
              from: './apps/merchant-service',
              message:
                'Web must not import backend apps. Use packages/api-types and the gateway REST API.',
            },
            {
              target: './apps/web',
              from: './packages/nest-dto',
              message:
                'Web must not import @packages/nest-dto. Use @packages/validation-schemas and @packages/api-types.',
            },
            {
              target: './apps/web',
              from: './packages/contracts',
              message:
                'Web must not import @packages/contracts. Use @packages/api-types and @packages/validation-schemas.',
            },
          ],
        },
      ],
    },
  },
];

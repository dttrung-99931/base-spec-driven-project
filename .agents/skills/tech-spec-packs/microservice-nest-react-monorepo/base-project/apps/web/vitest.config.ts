import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

const rootDir = path.dirname(fileURLToPath(import.meta.url));

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: {
      '@packages/api-types': path.resolve(rootDir, '../../packages/api-types/src/index.ts'),
      '@packages/validation-schemas': path.resolve(
        rootDir,
        '../../packages/validation-schemas/src/index.ts',
      ),
      '@packages/ui': path.resolve(rootDir, '../../packages/ui/src/index.ts'),
    },
    dedupe: ['react', 'react-dom'],
  },
  test: {
    environment: 'jsdom',
    setupFiles: ['./src/test/setup.ts'],
    include: ['src/**/*.{spec,test}.{ts,tsx}'],
    exclude: ['test/e2e/**', 'node_modules/**'],
    globals: false,
  },
});

import { withTimeout } from './with-timeout';

describe('withTimeout', () => {
  it('resolves when the promise finishes in time', async () => {
    await expect(withTimeout(Promise.resolve('ok'), 1000)).resolves.toBe('ok');
  });

  it('rejects when the promise exceeds the timeout', async () => {
    await expect(
      withTimeout(new Promise((resolve) => setTimeout(resolve, 50)), 10, 'slow'),
    ).rejects.toThrow('slow timed out');
  });
});

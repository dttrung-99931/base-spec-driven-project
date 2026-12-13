import type { INestApplicationContext, LoggerService } from '@nestjs/common';

/**
 * Register SIGTERM/SIGINT handlers so Nest closes connections before exit.
 */
export function setupGracefulShutdown(
  app: INestApplicationContext,
  logger: LoggerService,
  signals: NodeJS.Signals[] = ['SIGTERM', 'SIGINT'],
): void {
  for (const signal of signals) {
    process.on(signal, () => {
      void (async () => {
        logger.log?.(`Received ${signal}, shutting down gracefully`);
        try {
          await app.close();
          process.exit(0);
        } catch (error) {
          logger.error?.(
            `Graceful shutdown failed: ${error instanceof Error ? error.message : String(error)}`,
          );
          process.exit(1);
        }
      })();
    });
  }
}

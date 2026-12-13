import type { HealthIndicatorFunction } from '@nestjs/terminus';

/**
 * Wrap health indicator functions so callers can compose Terminus checks consistently.
 */
export function createHealthIndicators(
  indicators: HealthIndicatorFunction[],
): HealthIndicatorFunction[] {
  return indicators;
}

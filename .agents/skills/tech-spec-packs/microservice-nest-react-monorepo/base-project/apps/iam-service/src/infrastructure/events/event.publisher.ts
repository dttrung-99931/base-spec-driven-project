import { Injectable, type OnModuleDestroy } from '@nestjs/common';
import { withTimeout } from '@packages/common';
import Redis from 'ioredis';
import { env } from '../env';

@Injectable()
export class EventPublisher implements OnModuleDestroy {
  private readonly redis = new Redis(env.REDIS_URL, {
    maxRetriesPerRequest: 1,
    enableReadyCheck: true,
    lazyConnect: true,
  });

  async publish(channel: string, payload: unknown): Promise<void> {
    if (this.redis.status !== 'ready') {
      await withTimeout(this.redis.connect(), 3_000, 'redis.connect');
    }
    await withTimeout(
      this.redis.publish(channel, JSON.stringify(payload)),
      3_000,
      `redis.publish.${channel}`,
    );
  }

  async onModuleDestroy(): Promise<void> {
    await this.redis.quit();
  }
}

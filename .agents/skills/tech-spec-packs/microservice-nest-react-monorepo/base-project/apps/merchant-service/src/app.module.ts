import { Module } from '@nestjs/common';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { CommonModule, CorrelationIdInterceptor, GlobalRpcExceptionFilter } from '@packages/common';
import { HealthModule } from './health/health.module';
import { MerchantModule } from './modules/merchant/merchant.module';
import { PrismaModule } from './infrastructure/prisma/prisma.module';
import { EventsModule } from './infrastructure/events/events.module';

@Module({
  imports: [CommonModule, PrismaModule, EventsModule, HealthModule, MerchantModule],
  providers: [
    { provide: APP_INTERCEPTOR, useClass: CorrelationIdInterceptor },
    { provide: APP_FILTER, useClass: GlobalRpcExceptionFilter },
  ],
})
export class AppModule {}

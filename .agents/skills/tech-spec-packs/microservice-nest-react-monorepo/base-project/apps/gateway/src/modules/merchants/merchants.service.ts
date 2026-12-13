import {
  Inject,
  Injectable,
  NotFoundException,
  type OnModuleInit,
  ServiceUnavailableException,
} from '@nestjs/common';
import { type ClientGrpc } from '@nestjs/microservices';
import { Metadata } from '@grpc/grpc-js';
import { CORRELATION_ID_HEADER, CorrelationIdService, withTimeout } from '@packages/common';
import { MERCHANT_GRPC_CLIENT, MERCHANT_SERVICE_NAME } from '@packages/contracts';
import { type Observable, firstValueFrom } from 'rxjs';
import { env } from '../../infrastructure/env';
import type { MerchantGrpcService } from './merchants.grpc';

@Injectable()
export class MerchantsGatewayService implements OnModuleInit {
  private merchant!: MerchantGrpcService;

  constructor(
    @Inject(MERCHANT_GRPC_CLIENT) private readonly client: ClientGrpc,
    private readonly correlationIdService: CorrelationIdService,
  ) {}

  onModuleInit(): void {
    this.merchant = this.client.getService<MerchantGrpcService>(MERCHANT_SERVICE_NAME);
  }

  submit(
    userId: string,
    input: {
      storeName: string;
      description: string;
      phone: string;
      address: string;
    },
  ) {
    return this.call(this.merchant.SubmitApplication({ userId, ...input }, this.metadata()));
  }

  getMine(userId: string) {
    return this.call(this.merchant.GetMyApplication({ userId }, this.metadata())).catch(
      (error: unknown) => {
        if (this.isNotFound(error)) {
          throw new NotFoundException('Application not found');
        }
        throw error;
      },
    );
  }

  list(status?: string) {
    return this.call(
      this.merchant.ListApplications(
        { status: status ?? 'pending', pageSize: 50 },
        this.metadata(),
      ),
    );
  }

  approve(id: string) {
    return this.call(this.merchant.ApproveApplication({ id }, this.metadata()));
  }

  reject(id: string, reason: string) {
    return this.call(this.merchant.RejectApplication({ id, reason }, this.metadata()));
  }

  private metadata(): Metadata {
    const metadata = new Metadata();
    metadata.set(CORRELATION_ID_HEADER, this.correlationIdService.getId());
    return metadata;
  }

  private async call<T>(observable: Observable<T>): Promise<T> {
    try {
      return await withTimeout(firstValueFrom(observable), env.GRPC_TIMEOUT_MS, 'merchant.grpc');
    } catch (error) {
      if (error instanceof Error && error.message.includes('timed out')) {
        throw new ServiceUnavailableException('merchant-service timed out');
      }
      throw error;
    }
  }

  private isNotFound(error: unknown): boolean {
    if (!error || typeof error !== 'object') return false;
    const code = 'code' in error ? Number((error as { code: unknown }).code) : undefined;
    return code === 5;
  }
}

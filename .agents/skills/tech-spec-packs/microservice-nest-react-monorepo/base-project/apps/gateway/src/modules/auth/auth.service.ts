import {
  ConflictException,
  Inject,
  Injectable,
  type OnModuleInit,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { type ClientGrpc } from '@nestjs/microservices';
import { Metadata } from '@grpc/grpc-js';
import { CORRELATION_ID_HEADER, CorrelationIdService, withTimeout } from '@packages/common';
import type { UserRole } from '@packages/api-types';
import { IAM_GRPC_CLIENT, IAM_SERVICE_NAME } from '@packages/contracts';
import { type Observable, firstValueFrom } from 'rxjs';
import type { AuthUser } from '../../auth/auth-user';
import { env } from '../../infrastructure/env';
import type { IamGrpcService } from './auth.grpc';

@Injectable()
export class AuthGatewayService implements OnModuleInit {
  private iam!: IamGrpcService;

  constructor(
    @Inject(IAM_GRPC_CLIENT) private readonly client: ClientGrpc,
    private readonly correlationIdService: CorrelationIdService,
  ) {}

  onModuleInit(): void {
    this.iam = this.client.getService<IamGrpcService>(IAM_SERVICE_NAME);
  }

  async register(input: { email: string; password: string }) {
    try {
      return await this.call(
        this.iam.Register(
          { email: input.email, password: input.password, role: 'merchant' },
          this.metadata(),
        ),
      );
    } catch (error) {
      return this.rethrowAuthError(error);
    }
  }

  async login(input: { email: string; password: string }) {
    try {
      return await this.call(
        this.iam.Login({ email: input.email, password: input.password }, this.metadata()),
      );
    } catch (error) {
      return this.rethrowAuthError(error);
    }
  }

  async validateToken(token: string): Promise<AuthUser | null> {
    const result = await this.call(this.iam.ValidateToken({ token }, this.metadata()));
    if (!result.valid) {
      return null;
    }
    return {
      userId: result.userId,
      email: result.email,
      role: result.role as UserRole,
    };
  }

  private metadata(): Metadata {
    const metadata = new Metadata();
    metadata.set(CORRELATION_ID_HEADER, this.correlationIdService.getId());
    return metadata;
  }

  private async call<T>(observable: Observable<T>): Promise<T> {
    try {
      return await withTimeout(firstValueFrom(observable), env.GRPC_TIMEOUT_MS, 'iam.grpc');
    } catch (error) {
      if (error instanceof Error && error.message.includes('timed out')) {
        throw new ServiceUnavailableException('iam-service timed out');
      }
      throw error;
    }
  }

  private rethrowAuthError(error: unknown): never {
    const code = this.grpcCode(error);
    const message = error instanceof Error ? error.message : 'Auth error';
    if (code === 6) {
      throw new ConflictException(message);
    }
    if (code === 16) {
      throw new UnauthorizedException(message);
    }
    throw error;
  }

  private grpcCode(error: unknown): number | undefined {
    if (!error || typeof error !== 'object') return undefined;
    return 'code' in error ? Number((error as { code: unknown }).code) : undefined;
  }
}

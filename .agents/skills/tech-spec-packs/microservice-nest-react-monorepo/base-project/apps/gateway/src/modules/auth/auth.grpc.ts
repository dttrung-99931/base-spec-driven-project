import type {
  LoginRequest,
  LoginResponse,
  RegisterRequest,
  RegisterResponse,
  ValidateTokenRequest,
  ValidateTokenResponse,
} from '@packages/contracts';
import type { Metadata } from '@grpc/grpc-js';
import type { Observable } from 'rxjs';

export interface IamGrpcService {
  Register(data: RegisterRequest, metadata?: Metadata): Observable<RegisterResponse>;
  Login(data: LoginRequest, metadata?: Metadata): Observable<LoginResponse>;
  ValidateToken(data: ValidateTokenRequest, metadata?: Metadata): Observable<ValidateTokenResponse>;
}

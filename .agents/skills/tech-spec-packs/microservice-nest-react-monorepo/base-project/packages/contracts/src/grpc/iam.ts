import { existsSync } from 'node:fs';
import { join } from 'node:path';

export const IAM_V1_PACKAGE = 'iam.v1';
export const IAM_SERVICE_NAME = 'IamService';
export const IAM_GRPC_CLIENT = 'IAM_GRPC_CLIENT';

function resolveIamProtoPath(): string {
  const candidates = [
    join(__dirname, '..', 'proto', 'iam', 'v1', 'iam.proto'),
    join(__dirname, '..', '..', 'proto', 'iam', 'v1', 'iam.proto'),
  ];
  const found = candidates.find((candidate) => existsSync(candidate));
  if (!found) {
    throw new Error(`iam.proto not found. Tried: ${candidates.join(', ')}`);
  }
  return found;
}

export const IAM_V1_PROTO_PATH = resolveIamProtoPath();

export interface RegisterRequest {
  email: string;
  password: string;
  role?: string;
}

export interface RegisterResponse {
  userId: string;
  email: string;
  role: string;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  userId: string;
  email: string;
  role: string;
  token: string;
}

export interface ValidateTokenRequest {
  token: string;
}

export interface ValidateTokenResponse {
  userId: string;
  email: string;
  role: string;
  valid: boolean;
}

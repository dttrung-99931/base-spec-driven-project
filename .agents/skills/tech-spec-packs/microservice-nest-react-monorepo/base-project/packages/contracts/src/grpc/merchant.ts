import { existsSync } from 'node:fs';
import { join } from 'node:path';

export const MERCHANT_V1_PACKAGE = 'merchant.v1';
export const MERCHANT_SERVICE_NAME = 'MerchantService';
export const MERCHANT_GRPC_CLIENT = 'MERCHANT_GRPC_CLIENT';

function resolveMerchantProtoPath(): string {
  const candidates = [
    join(__dirname, '..', 'proto', 'merchant', 'v1', 'merchant.proto'),
    join(__dirname, '..', '..', 'proto', 'merchant', 'v1', 'merchant.proto'),
  ];
  const found = candidates.find((candidate) => existsSync(candidate));
  if (!found) {
    throw new Error(`merchant.proto not found. Tried: ${candidates.join(', ')}`);
  }
  return found;
}

export const MERCHANT_V1_PROTO_PATH = resolveMerchantProtoPath();

export interface MerchantApplicationMessage {
  id: string;
  userId: string;
  storeName: string;
  description: string;
  phone: string;
  address: string;
  status: string;
  rejectionReason: string;
  createdAt: string;
  updatedAt: string;
}

export interface SubmitApplicationRequest {
  userId: string;
  storeName: string;
  description: string;
  phone: string;
  address: string;
}

export interface GetMyApplicationRequest {
  userId: string;
}

export interface ListApplicationsRequest {
  status?: string;
  pageSize?: number;
}

export interface ListApplicationsResponse {
  applications: MerchantApplicationMessage[];
}

export interface ApproveApplicationRequest {
  id: string;
}

export interface RejectApplicationRequest {
  id: string;
  reason: string;
}

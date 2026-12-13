import type { MerchantApplicationStatus } from '@packages/api-types';

export type MerchantApplicationModel = {
  id: string;
  userId: string;
  storeName: string;
  description: string;
  phone: string;
  address: string;
  status: MerchantApplicationStatus;
  rejectionReason?: string | null;
  createdAt: string;
  updatedAt: string;
};

export type SubmitApplicationModel = {
  storeName: string;
  description: string;
  phone: string;
  address: string;
};

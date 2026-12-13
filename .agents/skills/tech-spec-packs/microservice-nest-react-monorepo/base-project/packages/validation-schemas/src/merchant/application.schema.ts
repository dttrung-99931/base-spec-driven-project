import { z } from 'zod';

export const merchantApplicationStatusSchema = z.enum(['draft', 'pending', 'approved', 'rejected']);

/** Public REST body — userId comes from JWT at the gateway. */
export const submitMerchantApplicationSchema = z.object({
  storeName: z.string().min(1).max(200),
  description: z.string().max(2000),
  phone: z.string().min(1).max(50),
  address: z.string().min(1).max(500),
});

/** gRPC submit payload including authenticated userId. */
export const submitApplicationRequestSchema = submitMerchantApplicationSchema.extend({
  userId: z.string().min(1),
});

export const merchantApplicationSchema = z.object({
  id: z.string().min(1),
  userId: z.string().min(1),
  storeName: z.string().min(1),
  description: z.string(),
  phone: z.string(),
  address: z.string(),
  status: merchantApplicationStatusSchema,
  rejectionReason: z.string().optional().nullable(),
  createdAt: z.string().min(1),
  updatedAt: z.string().min(1),
});

export const getMyApplicationRequestSchema = z.object({
  userId: z.string().min(1),
});

export const listMerchantApplicationsQuerySchema = z.object({
  status: merchantApplicationStatusSchema.optional().default('pending'),
});

export const listApplicationsRequestSchema = z.object({
  status: merchantApplicationStatusSchema.optional(),
  pageSize: z.coerce.number().int().positive().optional(),
});

export const approveApplicationRequestSchema = z.object({
  id: z.string().min(1),
});

export const rejectMerchantApplicationSchema = z.object({
  reason: z.string().min(1).max(1000),
});

export const rejectApplicationRequestSchema = z.object({
  id: z.string().min(1),
  reason: z.string().min(1).max(1000),
});

import { z } from 'zod';

export const MERCHANT_APPLICATION_SUBMITTED_EVENT = 'merchant.application.submitted';
export const MERCHANT_APPLICATION_APPROVED_EVENT = 'merchant.application.approved';
export const MERCHANT_APPLICATION_REJECTED_EVENT = 'merchant.application.rejected';

export const merchantApplicationEventSchema = z.object({
  applicationId: z.string().min(1),
  userId: z.string().min(1),
  storeName: z.string().min(1),
  status: z.enum(['pending', 'approved', 'rejected']),
  rejectionReason: z.string().optional(),
  occurredAt: z.string().datetime(),
  correlationId: z.string().min(1),
});

export type MerchantApplicationEvent = z.infer<typeof merchantApplicationEventSchema>;

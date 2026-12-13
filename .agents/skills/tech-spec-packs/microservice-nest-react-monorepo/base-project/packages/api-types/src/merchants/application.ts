import {
  listMerchantApplicationsQuerySchema,
  merchantApplicationSchema,
  merchantApplicationStatusSchema,
  rejectMerchantApplicationSchema,
  submitMerchantApplicationSchema,
} from '@packages/validation-schemas';
import type { z } from 'zod';

export type MerchantApplicationStatus = z.infer<typeof merchantApplicationStatusSchema>;
export type SubmitMerchantApplicationDto = z.infer<typeof submitMerchantApplicationSchema>;
export type MerchantApplicationDto = z.infer<typeof merchantApplicationSchema>;
export type ListMerchantApplicationsQueryDto = z.infer<typeof listMerchantApplicationsQuerySchema>;
export type RejectMerchantApplicationDto = z.infer<typeof rejectMerchantApplicationSchema>;

/** @deprecated Prefer `@packages/validation-schemas` for runtime schemas. */
export {
  merchantApplicationStatusSchema,
  submitMerchantApplicationSchema,
  merchantApplicationSchema,
  listMerchantApplicationsQuerySchema,
  rejectMerchantApplicationSchema,
};

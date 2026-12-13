import {
  approveApplicationRequestSchema,
  getMyApplicationRequestSchema,
  listApplicationsRequestSchema,
  listMerchantApplicationsQuerySchema,
  merchantApplicationSchema,
  rejectApplicationRequestSchema,
  rejectMerchantApplicationSchema,
  submitApplicationRequestSchema,
  submitMerchantApplicationSchema,
} from '@packages/validation-schemas';
import { createZodDto } from 'nestjs-zod';

export class SubmitMerchantApplicationDto extends createZodDto(submitMerchantApplicationSchema) {}

export class SubmitApplicationRequestDto extends createZodDto(submitApplicationRequestSchema) {}

export class MerchantApplicationDto extends createZodDto(merchantApplicationSchema) {}

export class GetMyApplicationRequestDto extends createZodDto(getMyApplicationRequestSchema) {}

export class ListMerchantApplicationsQueryDto extends createZodDto(
  listMerchantApplicationsQuerySchema,
) {}

export class ListApplicationsRequestDto extends createZodDto(listApplicationsRequestSchema) {}

export class ApproveApplicationRequestDto extends createZodDto(approveApplicationRequestSchema) {}

export class RejectMerchantApplicationDto extends createZodDto(rejectMerchantApplicationSchema) {}

export class RejectApplicationRequestDto extends createZodDto(rejectApplicationRequestSchema) {}

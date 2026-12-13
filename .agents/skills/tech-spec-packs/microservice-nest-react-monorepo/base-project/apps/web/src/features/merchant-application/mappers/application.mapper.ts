import type { MerchantApplicationDto, SubmitMerchantApplicationDto } from '@packages/api-types';
import type { MerchantApplicationModel, SubmitApplicationModel } from '../models/application.model';

export function toApplicationModel(dto: MerchantApplicationDto): MerchantApplicationModel {
  return {
    id: dto.id,
    userId: dto.userId,
    storeName: dto.storeName,
    description: dto.description,
    phone: dto.phone,
    address: dto.address,
    status: dto.status,
    rejectionReason: dto.rejectionReason,
    createdAt: dto.createdAt,
    updatedAt: dto.updatedAt,
  };
}

export function toSubmitDto(model: SubmitApplicationModel): SubmitMerchantApplicationDto {
  return {
    storeName: model.storeName,
    description: model.description,
    phone: model.phone,
    address: model.address,
  };
}

import type {
  ApproveApplicationRequestDto,
  GetMyApplicationRequestDto,
  ListApplicationsRequestDto,
  RejectApplicationRequestDto,
  SubmitApplicationRequestDto,
} from '@packages/nest-dto';
import type {
  ApproveApplicationModel,
  ApplicationStatusModel,
  ListApplicationsModel,
  MerchantApplicationModel,
  RejectApplicationModel,
  SubmitApplicationModel,
} from '../models/merchant.model';

export function toSubmitApplicationModel(dto: SubmitApplicationRequestDto): SubmitApplicationModel {
  return {
    userId: dto.userId,
    storeName: dto.storeName,
    description: dto.description,
    phone: dto.phone,
    address: dto.address,
  };
}

export function toGetMyApplicationUserId(dto: GetMyApplicationRequestDto): string {
  return dto.userId;
}

export function toListApplicationsModel(dto: ListApplicationsRequestDto): ListApplicationsModel {
  return {
    status: dto.status as ApplicationStatusModel | undefined,
    pageSize: dto.pageSize,
  };
}

export function toApproveApplicationModel(
  dto: ApproveApplicationRequestDto,
): ApproveApplicationModel {
  return { id: dto.id };
}

export function toRejectApplicationModel(dto: RejectApplicationRequestDto): RejectApplicationModel {
  return { id: dto.id, reason: dto.reason };
}

export function toMerchantApplicationMessage(model: MerchantApplicationModel) {
  return {
    id: model.id,
    userId: model.userId,
    storeName: model.storeName,
    description: model.description,
    phone: model.phone,
    address: model.address,
    status: model.status,
    rejectionReason: model.rejectionReason,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
  };
}

export function toListApplicationsResponse(applications: MerchantApplicationModel[]) {
  return {
    applications: applications.map(toMerchantApplicationMessage),
  };
}

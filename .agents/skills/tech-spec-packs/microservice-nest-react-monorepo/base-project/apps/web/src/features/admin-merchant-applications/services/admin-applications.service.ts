import type { BaseResponseModel } from '../../../shared/model/base/base-response.model';
import type { MerchantApplicationModel } from '../../merchant-application/models/application.model';
import { AdminApplicationsServiceImpl } from './admin-applications.service.impl';

export interface AdminApplicationsService {
  list(status?: string): Promise<BaseResponseModel<MerchantApplicationModel[]>>;
  approve(id: string): Promise<BaseResponseModel<MerchantApplicationModel>>;
  reject(id: string, reason: string): Promise<BaseResponseModel<MerchantApplicationModel>>;
}

export const adminApplicationsService: AdminApplicationsService =
  new AdminApplicationsServiceImpl();

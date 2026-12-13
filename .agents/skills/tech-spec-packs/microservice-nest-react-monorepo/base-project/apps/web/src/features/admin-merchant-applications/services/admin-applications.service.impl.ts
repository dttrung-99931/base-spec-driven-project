import type { MerchantApplicationDto } from '@packages/api-types';
import axiosInstance from '../../../shared/api/axios';
import { createSuccessResponseModel } from '../../../shared/model/base/base-response.model';
import { toApplicationModel } from '../../merchant-application/mappers/application.mapper';
import type { AdminApplicationsService } from './admin-applications.service';

type ListResponse = { applications: MerchantApplicationDto[] };

export class AdminApplicationsServiceImpl implements AdminApplicationsService {
  async list(status = 'pending') {
    const res = (await axiosInstance.get('/admin/merchant-applications', {
      params: { status },
    })) as ListResponse;
    return createSuccessResponseModel((res.applications ?? []).map(toApplicationModel));
  }

  async approve(id: string) {
    const res = (await axiosInstance.post(
      `/admin/merchant-applications/${id}/approve`,
    )) as MerchantApplicationDto;
    return createSuccessResponseModel(toApplicationModel(res));
  }

  async reject(id: string, reason: string) {
    const res = (await axiosInstance.post(`/admin/merchant-applications/${id}/reject`, {
      reason,
    })) as MerchantApplicationDto;
    return createSuccessResponseModel(toApplicationModel(res));
  }
}

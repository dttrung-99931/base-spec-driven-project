import type { MerchantApplicationDto } from '@packages/api-types';
import axiosInstance from '../../../shared/api/axios';
import { ApiError } from '../../../shared/errors/api-error';
import { createSuccessResponseModel } from '../../../shared/model/base/base-response.model';
import { toApplicationModel, toSubmitDto } from '../mappers/application.mapper';
import type { MerchantApplicationModel, SubmitApplicationModel } from '../models/application.model';
import type { MerchantApplicationService } from './merchant-application.service';

export class MerchantApplicationServiceImpl implements MerchantApplicationService {
  async getMine() {
    try {
      const res = (await axiosInstance.get('/merchants/applications/me')) as MerchantApplicationDto;
      return createSuccessResponseModel(toApplicationModel(res));
    } catch (error) {
      if (error instanceof ApiError && error.status === 404) {
        return createSuccessResponseModel<MerchantApplicationModel | null>(null);
      }
      throw error;
    }
  }

  async submit(request: SubmitApplicationModel) {
    const res = (await axiosInstance.post(
      '/merchants/applications',
      toSubmitDto(request),
    )) as MerchantApplicationDto;
    return createSuccessResponseModel(toApplicationModel(res));
  }
}

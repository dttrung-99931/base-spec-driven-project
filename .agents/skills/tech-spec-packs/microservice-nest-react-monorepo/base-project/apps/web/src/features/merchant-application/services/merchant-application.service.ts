import type { BaseResponseModel } from '../../../shared/model/base/base-response.model';
import type { MerchantApplicationModel, SubmitApplicationModel } from '../models/application.model';
import { MerchantApplicationServiceImpl } from './merchant-application.service.impl';

export interface MerchantApplicationService {
  getMine(): Promise<BaseResponseModel<MerchantApplicationModel | null>>;
  submit(request: SubmitApplicationModel): Promise<BaseResponseModel<MerchantApplicationModel>>;
}

export const merchantApplicationService: MerchantApplicationService =
  new MerchantApplicationServiceImpl();

import type { Metadata } from '@grpc/grpc-js';
import type {
  ApproveApplicationRequest,
  GetMyApplicationRequest,
  ListApplicationsRequest,
  ListApplicationsResponse,
  MerchantApplicationMessage,
  RejectApplicationRequest,
  SubmitApplicationRequest,
} from '@packages/contracts';
import type { Observable } from 'rxjs';

export interface MerchantGrpcService {
  SubmitApplication(
    data: SubmitApplicationRequest,
    metadata?: Metadata,
  ): Observable<MerchantApplicationMessage>;
  GetMyApplication(
    data: GetMyApplicationRequest,
    metadata?: Metadata,
  ): Observable<MerchantApplicationMessage>;
  ListApplications(
    data: ListApplicationsRequest,
    metadata?: Metadata,
  ): Observable<ListApplicationsResponse>;
  ApproveApplication(
    data: ApproveApplicationRequest,
    metadata?: Metadata,
  ): Observable<MerchantApplicationMessage>;
  RejectApplication(
    data: RejectApplicationRequest,
    metadata?: Metadata,
  ): Observable<MerchantApplicationMessage>;
}

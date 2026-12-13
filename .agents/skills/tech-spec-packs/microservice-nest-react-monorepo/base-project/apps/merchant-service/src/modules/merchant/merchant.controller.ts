import { BadRequestException, Controller, NotFoundException, UsePipes } from '@nestjs/common';
import { GrpcMethod, RpcException } from '@nestjs/microservices';
import { status } from '@grpc/grpc-js';
import {
  ApproveApplicationRequestDto,
  GetMyApplicationRequestDto,
  ListApplicationsRequestDto,
  RejectApplicationRequestDto,
  RpcZodValidationPipe,
  SubmitApplicationRequestDto,
} from '@packages/nest-dto';
import {
  toApproveApplicationModel,
  toGetMyApplicationUserId,
  toListApplicationsModel,
  toListApplicationsResponse,
  toMerchantApplicationMessage,
  toRejectApplicationModel,
  toSubmitApplicationModel,
} from './mappers/merchant.mapper';
import { MerchantService } from './merchant.service';

@Controller()
@UsePipes(RpcZodValidationPipe)
export class MerchantController {
  constructor(private readonly merchantService: MerchantService) {}

  @GrpcMethod('MerchantService', 'SubmitApplication')
  async submitApplication(data: SubmitApplicationRequestDto) {
    try {
      const result = await this.merchantService.submit(toSubmitApplicationModel(data));
      return toMerchantApplicationMessage(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('MerchantService', 'GetMyApplication')
  async getMyApplication(data: GetMyApplicationRequestDto) {
    try {
      const result = await this.merchantService.getMyApplication(toGetMyApplicationUserId(data));
      return toMerchantApplicationMessage(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('MerchantService', 'ListApplications')
  async listApplications(data: ListApplicationsRequestDto) {
    try {
      const list = toListApplicationsModel(data);
      const result = await this.merchantService.list(list.status, list.pageSize);
      return toListApplicationsResponse(result.applications);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('MerchantService', 'ApproveApplication')
  async approveApplication(data: ApproveApplicationRequestDto) {
    try {
      const result = await this.merchantService.approve(toApproveApplicationModel(data).id);
      return toMerchantApplicationMessage(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('MerchantService', 'RejectApplication')
  async rejectApplication(data: RejectApplicationRequestDto) {
    try {
      const result = await this.merchantService.reject(toRejectApplicationModel(data));
      return toMerchantApplicationMessage(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  private toRpcException(error: unknown): RpcException {
    if (error instanceof NotFoundException) {
      return new RpcException({ code: status.NOT_FOUND, message: error.message });
    }
    if (error instanceof BadRequestException) {
      return new RpcException({ code: status.INVALID_ARGUMENT, message: error.message });
    }
    const message = error instanceof Error ? error.message : 'Internal error';
    return new RpcException({ code: status.INTERNAL, message });
  }
}

import { ConflictException, Controller, UnauthorizedException, UsePipes } from '@nestjs/common';
import { GrpcMethod, RpcException } from '@nestjs/microservices';
import { status } from '@grpc/grpc-js';
import {
  LoginRequestDto,
  RegisterRequestDto,
  RpcZodValidationPipe,
  ValidateTokenRequestDto,
} from '@packages/nest-dto';
import { IamService } from './iam.service';
import {
  toLoginModel,
  toLoginResponse,
  toRegisterModel,
  toRegisterResponse,
  toValidateTokenModel,
  toValidateTokenResponse,
} from './mappers/iam.mapper';

@Controller()
@UsePipes(RpcZodValidationPipe)
export class IamController {
  constructor(private readonly iamService: IamService) {}

  @GrpcMethod('IamService', 'Register')
  async register(data: RegisterRequestDto) {
    try {
      const result = await this.iamService.register(toRegisterModel(data));
      return toRegisterResponse(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('IamService', 'Login')
  async login(data: LoginRequestDto) {
    try {
      const result = await this.iamService.login(toLoginModel(data));
      return toLoginResponse(result);
    } catch (error) {
      throw this.toRpcException(error);
    }
  }

  @GrpcMethod('IamService', 'ValidateToken')
  validateToken(data: ValidateTokenRequestDto) {
    const result = this.iamService.validateToken(toValidateTokenModel(data).token);
    return toValidateTokenResponse(result);
  }

  private toRpcException(error: unknown): RpcException {
    if (error instanceof ConflictException) {
      return new RpcException({ code: status.ALREADY_EXISTS, message: error.message });
    }
    if (error instanceof UnauthorizedException) {
      return new RpcException({ code: status.UNAUTHENTICATED, message: error.message });
    }
    const message = error instanceof Error ? error.message : 'Internal error';
    return new RpcException({ code: status.INTERNAL, message });
  }
}

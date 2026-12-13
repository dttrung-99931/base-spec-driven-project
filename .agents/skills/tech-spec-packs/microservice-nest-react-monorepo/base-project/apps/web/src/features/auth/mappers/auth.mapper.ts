import type {
  LoginRequestDto,
  LoginResponseDto,
  RegisterRequestDto,
  RegisterResponseDto,
} from '@packages/api-types';
import type { LoginRequestModel } from '../models/login-request.model';
import type { LoginModel } from '../models/login.model';
import type { RegisterRequestModel } from '../models/register-request.model';

export function toLoginModel(dto: LoginResponseDto): LoginModel {
  return {
    userId: dto.userId,
    email: dto.email,
    role: dto.role,
    token: dto.token,
  };
}

export function toLoginRequestDto(model: LoginRequestModel): LoginRequestDto {
  return {
    email: model.email,
    password: model.password,
  };
}

export function toRegisterRequestDto(model: RegisterRequestModel): RegisterRequestDto {
  return {
    email: model.email,
    password: model.password,
  };
}

export function toRegisterResponseModel(dto: RegisterResponseDto) {
  return {
    userId: dto.userId,
    email: dto.email,
    role: dto.role,
  };
}

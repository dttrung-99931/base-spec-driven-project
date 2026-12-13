import type {
  LoginRequestDto,
  RegisterRequestDto,
  ValidateTokenRequestDto,
} from '@packages/nest-dto';
import type {
  LoginModel,
  LoginResultModel,
  RegisterModel,
  RegisterResultModel,
  ValidateTokenModel,
  ValidateTokenResultModel,
} from '../models/iam.model';

export function toRegisterModel(dto: RegisterRequestDto): RegisterModel {
  return {
    email: dto.email,
    password: dto.password,
    role: dto.role,
  };
}

export function toLoginModel(dto: LoginRequestDto): LoginModel {
  return {
    email: dto.email,
    password: dto.password,
  };
}

export function toValidateTokenModel(dto: ValidateTokenRequestDto): ValidateTokenModel {
  return { token: dto.token };
}

export function toRegisterResponse(model: RegisterResultModel) {
  return {
    userId: model.userId,
    email: model.email,
    role: model.role,
  };
}

export function toLoginResponse(model: LoginResultModel) {
  return {
    userId: model.userId,
    email: model.email,
    role: model.role,
    token: model.token,
  };
}

export function toValidateTokenResponse(model: ValidateTokenResultModel) {
  return {
    userId: model.userId,
    email: model.email,
    role: model.role,
    valid: model.valid,
  };
}

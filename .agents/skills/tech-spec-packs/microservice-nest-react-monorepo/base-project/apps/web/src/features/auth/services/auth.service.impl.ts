import type { LoginResponseDto, RegisterResponseDto } from '@packages/api-types';
import axiosInstance from '../../../shared/api/axios';
import { createSuccessResponseModel } from '../../../shared/model/base/base-response.model';
import { storageService } from '../../../shared/services/storage.service';
import {
  toLoginModel,
  toLoginRequestDto,
  toRegisterRequestDto,
  toRegisterResponseModel,
} from '../mappers/auth.mapper';
import type { LoginRequestModel } from '../models/login-request.model';
import type { LoginModel } from '../models/login.model';
import type { RegisterRequestModel } from '../models/register-request.model';
import type { AuthService } from './auth.service';

export class AuthServiceImpl implements AuthService {
  getLogin(): LoginModel | null {
    return storageService.getLogin();
  }

  saveLogin(login: LoginModel): void {
    storageService.setLogin(login);
  }

  async register(request: RegisterRequestModel) {
    const res = (await axiosInstance.post(
      '/auth/register',
      toRegisterRequestDto(request),
    )) as RegisterResponseDto;
    return createSuccessResponseModel(toRegisterResponseModel(res));
  }

  async login(request: LoginRequestModel) {
    const res = (await axiosInstance.post(
      '/auth/login',
      toLoginRequestDto(request),
    )) as LoginResponseDto;
    return createSuccessResponseModel(toLoginModel(res));
  }

  async logout(): Promise<void> {
    try {
      await axiosInstance.post('/auth/logout');
    } finally {
      storageService.removeLogin();
    }
  }
}

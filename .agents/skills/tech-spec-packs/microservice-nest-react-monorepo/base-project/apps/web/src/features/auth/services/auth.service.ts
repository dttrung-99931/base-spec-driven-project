import type { BaseResponseModel } from '../../../shared/model/base/base-response.model';
import type { LoginRequestModel } from '../models/login-request.model';
import type { LoginModel } from '../models/login.model';
import type { RegisterRequestModel } from '../models/register-request.model';
import { AuthServiceImpl } from './auth.service.impl';

export type RegisterResultModel = {
  userId: string;
  email: string;
  role: LoginModel['role'];
};

export interface AuthService {
  getLogin(): LoginModel | null;
  saveLogin(login: LoginModel): void;
  register(request: RegisterRequestModel): Promise<BaseResponseModel<RegisterResultModel>>;
  login(request: LoginRequestModel): Promise<BaseResponseModel<LoginModel>>;
  logout(): Promise<void>;
}

export const authService: AuthService = new AuthServiceImpl();

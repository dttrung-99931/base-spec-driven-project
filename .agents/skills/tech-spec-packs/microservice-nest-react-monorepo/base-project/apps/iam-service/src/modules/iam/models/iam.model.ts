export type UserRoleModel = 'admin' | 'merchant' | 'customer';

export type RegisterModel = {
  email: string;
  password: string;
  role?: string;
};

export type LoginModel = {
  email: string;
  password: string;
};

export type ValidateTokenModel = {
  token: string;
};

export type RegisterResultModel = {
  userId: string;
  email: string;
  role: UserRoleModel;
};

export type LoginResultModel = {
  userId: string;
  email: string;
  role: UserRoleModel;
  token: string;
};

export type ValidateTokenResultModel = {
  userId: string;
  email: string;
  role: UserRoleModel | '';
  valid: boolean;
};

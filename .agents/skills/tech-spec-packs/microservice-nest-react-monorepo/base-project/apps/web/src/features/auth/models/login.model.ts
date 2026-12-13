import type { UserRole } from '@packages/api-types';

export type LoginModel = {
  userId: string;
  email: string;
  role: UserRole;
  token: string;
};

import type { UserRole } from '@packages/api-types';

export type AuthUser = {
  userId: string;
  email: string;
  role: UserRole;
};

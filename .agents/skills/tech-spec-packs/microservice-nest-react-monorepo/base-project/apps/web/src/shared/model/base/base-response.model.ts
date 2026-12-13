import type { ApiError } from '../../errors/api-error';

export type BaseResponseModel<T> = {
  status: number;
  data: T | null;
  error?: ApiError;
  success: boolean;
};

export function createSuccessResponseModel<T>(data: T): BaseResponseModel<T> {
  return {
    status: 200,
    data,
    success: true,
  };
}

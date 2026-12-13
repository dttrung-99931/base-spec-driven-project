import { useQuery, type RefetchOptions } from '@tanstack/react-query';
import { useEffect } from 'react';
import { showErrorToast } from '../../../utils/toast';
import { ApiError } from '../../errors/api-error';
import type { BaseResponseModel } from '../../model/base/base-response.model';

function unwrapBaseResponseModel<TModel>(raw: BaseResponseModel<TModel>): TModel {
  return raw.data as TModel;
}

export function useAppQuery<TModel>({
  queryKey,
  queryFn,
  onError,
  select,
}: UseAppQueryParams<TModel>): UseQueryCustomResult<TModel> {
  const { isLoading, data, error, refetch } = useQuery<BaseResponseModel<TModel>, ApiError, TModel>(
    {
      queryKey,
      queryFn,
      select: select ?? unwrapBaseResponseModel,
    },
  );

  useEffect(() => {
    if (onError) {
      onError(error);
      return;
    }
    if (error) {
      showErrorToast(error.message);
    }
  }, [error, onError]);

  return {
    isLoading,
    data: data as TModel,
    error: error ?? null,
    refetch,
  };
}

export type RefetchFuncType = (options?: RefetchOptions) => Promise<unknown>;

export interface UseQueryCustomResult<TData = unknown> {
  data: TData;
  error: ApiError | null;
  isLoading: boolean;
  refetch: RefetchFuncType;
}

export type UseAppQueryParams<TModel> = {
  queryKey: unknown[];
  queryFn: () => Promise<BaseResponseModel<TModel>>;
  select?: (data: BaseResponseModel<TModel>) => TModel;
  onError?: (error: ApiError | null) => void;
};

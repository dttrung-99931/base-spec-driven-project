import { useMutation, type UseMutateFunction } from '@tanstack/react-query';
import { showErrorToast } from '../../../utils/toast';
import { ApiError } from '../../errors/api-error';
import type { BaseResponseModel } from '../../model/base/base-response.model';

export function useAppMutation<TRequestModel, TResponseModel>(
  params: UseAppMutationParams<TRequestModel, TResponseModel>,
): UseMutationCustomResult<TRequestModel, TResponseModel> {
  const { mutationFn, onSuccess, onError } = params;

  const { isPending, data, error, mutate } = useMutation<
    BaseResponseModel<TResponseModel>,
    ApiError,
    TRequestModel
  >({
    mutationFn,
    onSuccess: (response) => {
      if (!response.success || response.data == null) {
        const failure = response.error ?? new ApiError('Request failed', response.status);
        if (onError) {
          onError(failure);
          return;
        }
        showErrorToast(failure.message);
        return;
      }
      onSuccess?.(response.data);
    },
    onError: (mutationError) => {
      if (onError) {
        onError(mutationError);
        return;
      }
      showErrorToast(mutationError.message);
    },
  });

  return {
    isLoading: isPending,
    data: data?.data ?? null,
    error: error ?? null,
    mutate,
  };
}

export type UseMutationCustomResult<TRequestModel, TResponseModel> = {
  isLoading: boolean;
  data: TResponseModel | null;
  error: ApiError | null;
  mutate: UseMutateFunction<BaseResponseModel<TResponseModel>, ApiError, TRequestModel, unknown>;
};

type UseAppMutationParams<TRequestModel, TResponseModel> = {
  mutationFn: (request: TRequestModel) => Promise<BaseResponseModel<TResponseModel>>;
  onSuccess?: (data: TResponseModel) => void;
  onError?: (error: ApiError) => void;
};

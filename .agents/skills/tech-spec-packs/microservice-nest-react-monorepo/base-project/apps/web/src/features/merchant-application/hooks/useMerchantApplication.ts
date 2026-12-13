import { submitMerchantApplicationSchema } from '@packages/validation-schemas';
import { useQueryClient } from '@tanstack/react-query';
import { useAppForm } from '../../../shared/hooks/base/useAppForm';
import { useAppMutation } from '../../../shared/hooks/base/useAppMutation';
import { useAppQuery } from '../../../shared/hooks/base/useAppQuery';
import type { MerchantApplicationModel, SubmitApplicationModel } from '../models/application.model';
import { merchantApplicationService } from '../services/merchant-application.service';

export function useMerchantApplication() {
  const queryClient = useQueryClient();
  const query = useAppQuery<MerchantApplicationModel | null>({
    queryKey: ['merchant-application', 'me'],
    queryFn: () => merchantApplicationService.getMine(),
  });

  const { isLoading, mutate } = useAppMutation<SubmitApplicationModel, MerchantApplicationModel>({
    mutationFn: (request) => merchantApplicationService.submit(request),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['merchant-application', 'me'] });
    },
  });

  const { form } = useAppForm<SubmitApplicationModel>({
    schema: submitMerchantApplicationSchema,
    defaultValues: {
      storeName: '',
      description: '',
      phone: '',
      address: '',
    },
    onSubmit: ({ value }) => mutate(value),
  });

  return {
    application: query.data ?? null,
    isLoadingApplication: query.isLoading,
    form,
    isSubmitting: isLoading,
  };
}

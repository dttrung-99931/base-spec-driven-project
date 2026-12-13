import { registerRequestSchema } from '@packages/validation-schemas';
import { useNavigate } from '@tanstack/react-router';
import { useAppForm, type UseFormResult } from '../../../shared/hooks/base/useAppForm';
import { useAppMutation } from '../../../shared/hooks/base/useAppMutation';
import type { RegisterRequestModel } from '../models/register-request.model';
import { authService, type RegisterResultModel } from '../services/auth.service';

export function useRegisterForm(): UseFormResult<RegisterRequestModel> {
  const navigate = useNavigate();
  const { isLoading, mutate } = useAppMutation<RegisterRequestModel, RegisterResultModel>({
    mutationFn: (request) => authService.register(request),
    onSuccess: () => {
      void navigate({ to: '/login' });
    },
  });

  const { form } = useAppForm<RegisterRequestModel>({
    schema: registerRequestSchema,
    defaultValues: {
      email: '',
      password: '',
    },
    onSubmit: ({ value }) => {
      mutate(value);
    },
  });

  return { form, isLoading };
}

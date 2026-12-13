import { loginRequestSchema } from '@packages/validation-schemas';
import { useNavigate } from '@tanstack/react-router';
import { useAppForm, type UseFormResult } from '../../../shared/hooks/base/useAppForm';
import { useAppMutation } from '../../../shared/hooks/base/useAppMutation';
import { useAuth } from '../../../shared/hooks/useAuth';
import type { LoginRequestModel } from '../models/login-request.model';
import type { LoginModel } from '../models/login.model';
import { authService } from '../services/auth.service';

function homeForRole(role: LoginModel['role']): string {
  if (role === 'admin') return '/admin/applications';
  if (role === 'merchant') return '/merchant/application';
  return '/';
}

export function useLoginForm(): UseFormResult<LoginRequestModel> {
  const { setLogin } = useAuth();
  const navigate = useNavigate();
  const { isLoading, mutate } = useAppMutation<LoginRequestModel, LoginModel>({
    mutationFn: (request) => authService.login(request),
    onSuccess: (data) => {
      setLogin(data);
      void navigate({ to: homeForRole(data.role) });
    },
  });

  const { form } = useAppForm<LoginRequestModel>({
    schema: loginRequestSchema,
    defaultValues: {
      email: '',
      password: '',
    },
    onSubmit: ({ value }) => {
      mutate(value);
    },
  });

  return {
    form,
    isLoading,
  };
}

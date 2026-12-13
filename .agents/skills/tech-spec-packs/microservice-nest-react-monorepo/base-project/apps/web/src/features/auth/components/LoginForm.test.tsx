import { loginRequestSchema } from '@packages/validation-schemas';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { useAppForm } from '../../../shared/hooks/base/useAppForm';
import { LoginForm } from './LoginForm';

vi.mock('../hooks/useLoginForm', () => ({
  useLoginForm: () => {
    const { form } = useAppForm({
      schema: loginRequestSchema,
      defaultValues: {
        email: '',
        password: '',
      },
    });
    return { form, isLoading: false };
  },
}));

describe('LoginForm', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('renders email and password fields with Login disabled until dirty valid input', async () => {
    const user = userEvent.setup();
    render(<LoginForm />);

    const email = screen.getByPlaceholderText('Email');
    const password = screen.getByPlaceholderText('Password');
    const submit = screen.getByRole('button', { name: 'Login' });

    expect(submit).toBeDisabled();

    await user.type(email, 'm@example.com');
    await user.type(password, 'secret12');

    expect(submit).toBeEnabled();
  });
});

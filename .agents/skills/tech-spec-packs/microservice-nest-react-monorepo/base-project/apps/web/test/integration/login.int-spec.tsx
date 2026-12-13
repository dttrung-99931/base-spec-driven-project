import { screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import type { ReactNode } from 'react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { AuthPage } from '../../src/features/auth/pages/AuthPage';
import { createSuccessResponseModel } from '../../src/shared/model/base/base-response.model';
import { renderWithProviders } from '../../src/test/render';

const loginMock = vi.fn();
const navigateMock = vi.fn();

vi.mock('@tanstack/react-router', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@tanstack/react-router')>();
  return {
    ...actual,
    useNavigate: () => navigateMock,
    Link: ({
      children,
      to,
      className,
    }: {
      children: ReactNode;
      to: string;
      className?: string;
    }) => (
      <a href={to} className={className}>
        {children}
      </a>
    ),
  };
});

vi.mock('../../src/features/auth/services/auth.service', () => ({
  authService: {
    getLogin: () => null,
    saveLogin: vi.fn(),
    register: vi.fn(),
    login: (...args: unknown[]) => loginMock(...args),
    logout: vi.fn(),
  },
}));

describe('login feature integration', () => {
  beforeEach(() => {
    loginMock.mockReset();
    navigateMock.mockReset();
    loginMock.mockResolvedValue(
      createSuccessResponseModel({
        userId: 'u1',
        email: 'm@example.com',
        role: 'merchant' as const,
        token: 'tok',
      }),
    );
  });

  it('submits login through AuthPage and navigates merchant home', async () => {
    const user = userEvent.setup();
    renderWithProviders(<AuthPage />);

    expect(screen.getByRole('heading', { name: 'Sign in' })).toBeInTheDocument();

    await user.type(screen.getByPlaceholderText('Email'), 'm@example.com');
    await user.type(screen.getByPlaceholderText('Password'), 'secret12');
    await user.click(screen.getByRole('button', { name: 'Login' }));

    await waitFor(() => {
      expect(loginMock).toHaveBeenCalledWith({
        email: 'm@example.com',
        password: 'secret12',
      });
    });

    await waitFor(() => {
      expect(navigateMock).toHaveBeenCalledWith({ to: '/merchant/application' });
    });
  });
});

import { UnauthorizedException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtAuthGuard } from './jwt-auth.guard';

describe('JwtAuthGuard', () => {
  const reflector = {
    getAllAndOverride: jest.fn(),
  };
  const authService = {
    validateToken: jest.fn(),
  };

  let guard: JwtAuthGuard;

  beforeEach(() => {
    jest.clearAllMocks();
    guard = new JwtAuthGuard(reflector as unknown as Reflector, authService as never);
  });

  function context(authorization?: string) {
    const request = {
      headers: authorization ? { authorization } : {},
      user: undefined as unknown,
    };
    return {
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => request,
      }),
      request,
    };
  }

  it('allows public routes without a token', async () => {
    reflector.getAllAndOverride.mockReturnValue(true);
    await expect(guard.canActivate(context() as never)).resolves.toBe(true);
    expect(authService.validateToken).not.toHaveBeenCalled();
  });

  it('rejects missing bearer token with 401', async () => {
    reflector.getAllAndOverride.mockReturnValue(false);
    await expect(guard.canActivate(context() as never)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('attaches user when token is valid', async () => {
    reflector.getAllAndOverride.mockReturnValue(false);
    authService.validateToken.mockResolvedValue({
      userId: 'u1',
      email: 'm@example.com',
      role: 'merchant',
    });
    const ctx = context('Bearer good-token');
    await expect(guard.canActivate(ctx as never)).resolves.toBe(true);
    expect(ctx.request.user).toEqual({
      userId: 'u1',
      email: 'm@example.com',
      role: 'merchant',
    });
  });
});

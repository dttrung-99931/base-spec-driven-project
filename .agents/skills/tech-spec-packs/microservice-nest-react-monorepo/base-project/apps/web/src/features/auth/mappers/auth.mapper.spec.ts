import { describe, expect, it } from 'vitest';
import {
  toLoginModel,
  toLoginRequestDto,
  toRegisterRequestDto,
  toRegisterResponseModel,
} from './auth.mapper';

describe('auth.mapper', () => {
  it('maps login response DTO to LoginModel', () => {
    expect(
      toLoginModel({
        userId: 'u1',
        email: 'm@example.com',
        role: 'merchant',
        token: 'tok',
      }),
    ).toEqual({
      userId: 'u1',
      email: 'm@example.com',
      role: 'merchant',
      token: 'tok',
    });
  });

  it('maps login request model to DTO', () => {
    expect(
      toLoginRequestDto({
        email: 'm@example.com',
        password: 'secret12',
      }),
    ).toEqual({
      email: 'm@example.com',
      password: 'secret12',
    });
  });

  it('maps register request and response', () => {
    expect(
      toRegisterRequestDto({
        email: 'm@example.com',
        password: 'secret12',
      }),
    ).toEqual({
      email: 'm@example.com',
      password: 'secret12',
    });

    expect(
      toRegisterResponseModel({
        userId: 'u2',
        email: 'm@example.com',
        role: 'merchant',
      }),
    ).toEqual({
      userId: 'u2',
      email: 'm@example.com',
      role: 'merchant',
    });
  });
});

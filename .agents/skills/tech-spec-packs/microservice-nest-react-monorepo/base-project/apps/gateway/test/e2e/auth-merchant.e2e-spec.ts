import { type INestApplication } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { JwtAuthGuard } from '../../src/auth/jwt-auth.guard';
import { RolesGuard } from '../../src/auth/roles.guard';
import { AuthController } from '../../src/modules/auth/auth.controller';
import { AuthGatewayService } from '../../src/modules/auth/auth.service';
import { MerchantsController } from '../../src/modules/merchants/merchants.controller';
import { MerchantsGatewayService } from '../../src/modules/merchants/merchants.service';

describe('Auth + merchant gateway e2e', () => {
  let app: INestApplication;

  const authService = {
    register: jest.fn(),
    login: jest.fn(),
    validateToken: jest.fn(),
  };

  const merchantsService = {
    submit: jest.fn(),
    getMine: jest.fn(),
    list: jest.fn(),
    approve: jest.fn(),
    reject: jest.fn(),
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [AuthController, MerchantsController],
      providers: [
        { provide: AuthGatewayService, useValue: authService },
        { provide: MerchantsGatewayService, useValue: merchantsService },
        { provide: APP_GUARD, useClass: JwtAuthGuard },
        { provide: APP_GUARD, useClass: RolesGuard },
      ],
    }).compile();

    app = moduleRef.createNestApplication();
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('registers and logs in without a token', async () => {
    authService.register.mockResolvedValue({
      userId: 'm-1',
      email: 'm@example.com',
      role: 'merchant',
    });
    authService.login.mockResolvedValue({
      userId: 'm-1',
      email: 'm@example.com',
      role: 'merchant',
      token: 'merchant-token',
    });

    await request(app.getHttpServer())
      .post('/auth/register')
      .send({ email: 'm@example.com', password: 'secret12' })
      .expect(201);

    const login = await request(app.getHttpServer())
      .post('/auth/login')
      .send({ email: 'm@example.com', password: 'secret12' })
      .expect(200);

    expect(login.body.token).toBe('merchant-token');
  });

  it('returns 401 without token on merchant routes', async () => {
    await request(app.getHttpServer()).get('/merchants/applications/me').expect(401);
  });

  it('forbids merchant on admin list', async () => {
    authService.validateToken.mockResolvedValue({
      userId: 'm-1',
      email: 'm@example.com',
      role: 'merchant',
    });

    await request(app.getHttpServer())
      .get('/admin/merchant-applications')
      .set('Authorization', 'Bearer merchant-token')
      .expect(403);
  });

  it('allows admin to list applications', async () => {
    authService.validateToken.mockResolvedValue({
      userId: 'admin-1',
      email: 'admin@example.com',
      role: 'admin',
    });
    merchantsService.list.mockResolvedValue({ applications: [] });

    await request(app.getHttpServer())
      .get('/admin/merchant-applications')
      .set('Authorization', 'Bearer admin-token')
      .expect(200);

    expect(merchantsService.list).toHaveBeenCalled();
  });
});

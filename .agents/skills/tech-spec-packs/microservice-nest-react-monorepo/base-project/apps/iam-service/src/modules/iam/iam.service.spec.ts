import { ConflictException, UnauthorizedException } from '@nestjs/common';
import { IamService } from './iam.service';

describe('IamService', () => {
  const repository = {
    create: jest.fn(),
    findByEmail: jest.fn(),
    findById: jest.fn(),
    findAdmin: jest.fn(),
  };
  const logger = { log: jest.fn() };

  let service: IamService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new IamService(repository as never, logger as never);
  });

  it('registers a merchant', async () => {
    repository.findByEmail.mockResolvedValue(null);
    repository.create.mockResolvedValue({
      id: 'u1',
      email: 'm@example.com',
      role: 'merchant',
      passwordHash: 'hash',
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    const result = await service.register({
      email: 'm@example.com',
      password: 'secret1',
    });

    expect(result).toEqual({
      userId: 'u1',
      email: 'm@example.com',
      role: 'merchant',
    });
  });

  it('rejects duplicate email', async () => {
    repository.findByEmail.mockResolvedValue({ id: 'u1' });
    await expect(
      service.register({ email: 'm@example.com', password: 'secret1' }),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('rejects invalid login', async () => {
    repository.findByEmail.mockResolvedValue(null);
    await expect(
      service.login({ email: 'm@example.com', password: 'secret1' }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('seeds admin once when none exists', async () => {
    const admin = {
      id: 'admin-1',
      email: 'admin@example.com',
      role: 'admin',
      passwordHash: 'hash',
      createdAt: new Date(),
      updatedAt: new Date(),
    };
    repository.findAdmin.mockResolvedValueOnce(null).mockResolvedValueOnce(admin);
    repository.create.mockResolvedValue(admin);

    await service.onModuleInit();
    await service.onModuleInit();

    expect(repository.create).toHaveBeenCalledTimes(1);
    expect(repository.create).toHaveBeenCalledWith(
      expect.objectContaining({
        email: 'admin@example.com',
        role: 'admin',
      }),
    );
  });

  it('skips admin seed when admin already exists', async () => {
    repository.findAdmin.mockResolvedValue({ id: 'admin-1' });
    await service.onModuleInit();
    expect(repository.create).not.toHaveBeenCalled();
  });
});

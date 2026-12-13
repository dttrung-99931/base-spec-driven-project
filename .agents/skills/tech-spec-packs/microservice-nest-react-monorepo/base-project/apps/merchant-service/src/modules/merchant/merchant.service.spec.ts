import { BadRequestException, NotFoundException } from '@nestjs/common';
import { MerchantService } from './merchant.service';

describe('MerchantService', () => {
  const repository = {
    create: jest.fn(),
    findByUserId: jest.fn(),
    findById: jest.fn(),
    findMany: jest.fn(),
    update: jest.fn(),
  };
  const events = { publish: jest.fn().mockResolvedValue(undefined) };
  const correlationIdService = { getId: jest.fn().mockReturnValue('corr-1') };

  let service: MerchantService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new MerchantService(
      repository as never,
      events as never,
      correlationIdService as never,
    );
  });

  it('submits a new application as pending', async () => {
    repository.findByUserId.mockResolvedValue(null);
    repository.create.mockResolvedValue({
      id: 'a1',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      status: 'pending',
      rejectionReason: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    const result = await service.submit({
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
    });

    expect(result.status).toBe('pending');
    expect(events.publish).toHaveBeenCalled();
  });

  it('approves pending application', async () => {
    repository.findById.mockResolvedValue({
      id: 'a1',
      status: 'pending',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      rejectionReason: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    repository.update.mockResolvedValue({
      id: 'a1',
      status: 'approved',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      rejectionReason: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    const result = await service.approve('a1');
    expect(result.status).toBe('approved');
  });

  it('rejects without reason', async () => {
    await expect(service.reject({ id: 'a1', reason: '' })).rejects.toBeInstanceOf(
      BadRequestException,
    );
  });

  it('rejects pending application with reason', async () => {
    repository.findById.mockResolvedValue({
      id: 'a1',
      status: 'pending',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      rejectionReason: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    repository.update.mockResolvedValue({
      id: 'a1',
      status: 'rejected',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      rejectionReason: 'Incomplete docs',
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    const result = await service.reject({ id: 'a1', reason: 'Incomplete docs' });
    expect(result.status).toBe('rejected');
    expect(result.rejectionReason).toBe('Incomplete docs');
  });

  it('idempotent approve when already approved', async () => {
    const approved = {
      id: 'a1',
      status: 'approved',
      userId: 'u1',
      storeName: 'Shop',
      description: '',
      phone: '1',
      address: 'Addr',
      rejectionReason: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    };
    repository.findById.mockResolvedValue(approved);

    const result = await service.approve('a1');
    expect(result.status).toBe('approved');
    expect(repository.update).not.toHaveBeenCalled();
  });

  it('getMyApplication not found', async () => {
    repository.findByUserId.mockResolvedValue(null);
    await expect(service.getMyApplication('u1')).rejects.toBeInstanceOf(NotFoundException);
  });
});

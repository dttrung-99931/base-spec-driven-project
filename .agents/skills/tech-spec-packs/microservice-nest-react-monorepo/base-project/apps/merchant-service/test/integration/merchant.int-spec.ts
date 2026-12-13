import { PostgreSqlContainer } from '@testcontainers/postgresql';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { PrismaClient } from '../../src/generated/prisma';
import { MerchantRepository } from '../../src/modules/merchant/merchant.repository';
import { MerchantService } from '../../src/modules/merchant/merchant.service';

describe('MerchantService integration', () => {
  let prisma: PrismaClient;
  let service: MerchantService;
  let postgres: Awaited<ReturnType<PostgreSqlContainer['start']>>;

  beforeAll(async () => {
    postgres = await new PostgreSqlContainer('postgres:16-alpine').start();
    process.env.MERCHANT_DATABASE_URL = postgres.getConnectionUri();

    const schemaPath = path.join(__dirname, '../../prisma/schema.prisma');
    execFileSync('pnpm', ['exec', 'prisma', 'migrate', 'deploy', '--schema', schemaPath], {
      cwd: path.join(__dirname, '../..'),
      env: process.env,
      stdio: 'inherit',
    });

    prisma = new PrismaClient();
    await prisma.$connect();
    const repository = new MerchantRepository(prisma as never);
    const events = { publish: jest.fn().mockResolvedValue(undefined) };
    const correlationIdService = { getId: () => 'corr-int-1' };
    service = new MerchantService(repository, events as never, correlationIdService as never);
  }, 120_000);

  afterAll(async () => {
    await prisma?.$disconnect();
    await postgres?.stop();
  });

  it('submit → list pending → approve/reject with resubmit', async () => {
    const first = await service.submit({
      userId: 'user-1',
      storeName: 'Shop One',
      description: 'Desc',
      phone: '111',
      address: 'Addr 1',
    });
    expect(first.status).toBe('pending');

    const pending = await service.list('pending');
    expect(pending.applications.some((item) => item.id === first.id)).toBe(true);

    const approved = await service.approve(first.id);
    expect(approved.status).toBe('approved');
    const approvedAgain = await service.approve(first.id);
    expect(approvedAgain.status).toBe('approved');

    const second = await service.submit({
      userId: 'user-2',
      storeName: 'Shop Two',
      description: 'Desc',
      phone: '222',
      address: 'Addr 2',
    });
    const rejected = await service.reject(second.id, 'Missing license');
    expect(rejected.status).toBe('rejected');

    const resubmitted = await service.submit({
      userId: 'user-2',
      storeName: 'Shop Two Updated',
      description: 'Fixed',
      phone: '222',
      address: 'Addr 2',
    });
    expect(resubmitted.status).toBe('pending');
    expect(resubmitted.storeName).toBe('Shop Two Updated');
  });
});

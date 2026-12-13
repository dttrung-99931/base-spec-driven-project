import { PostgreSqlContainer } from '@testcontainers/postgresql';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { PrismaClient } from '../../src/generated/prisma';
import { IamRepository } from '../../src/modules/iam/iam.repository';
import { IamService } from '../../src/modules/iam/iam.service';

describe('IamService integration', () => {
  let prisma: PrismaClient;
  let service: IamService;
  let container: Awaited<ReturnType<PostgreSqlContainer['start']>>;

  beforeAll(async () => {
    container = await new PostgreSqlContainer('postgres:16-alpine').start();
    process.env.IAM_DATABASE_URL = container.getConnectionUri();

    const schemaPath = path.join(__dirname, '../../prisma/schema.prisma');
    execFileSync('pnpm', ['exec', 'prisma', 'migrate', 'deploy', '--schema', schemaPath], {
      cwd: path.join(__dirname, '../..'),
      env: process.env,
      stdio: 'inherit',
    });

    prisma = new PrismaClient();
    await prisma.$connect();
    const repository = new IamRepository(prisma as never);
    const logger = { log: jest.fn() };
    service = new IamService(repository, logger as never);
    await service.onModuleInit();
  }, 120_000);

  afterAll(async () => {
    await prisma?.$disconnect();
    await container?.stop();
  });

  it('registers merchant, rejects duplicate, logs in, seeds admin once', async () => {
    const registered = await service.register({
      email: 'merchant@example.com',
      password: 'secret12',
    });
    expect(registered.role).toBe('merchant');

    await expect(
      service.register({ email: 'merchant@example.com', password: 'secret12' }),
    ).rejects.toThrow(/already registered/i);

    const login = await service.login({
      email: 'merchant@example.com',
      password: 'secret12',
    });
    expect(login.token).toBeTruthy();
    expect(login.role).toBe('merchant');

    const admins = await prisma.user.findMany({ where: { role: 'admin' } });
    expect(admins).toHaveLength(1);

    await service.onModuleInit();
    const adminsAfter = await prisma.user.findMany({ where: { role: 'admin' } });
    expect(adminsAfter).toHaveLength(1);
  });
});

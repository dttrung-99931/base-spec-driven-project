import { {{FeatureName}}Service } from './{{featureName}}.service';

describe('{{FeatureName}}Service', () => {
  const repository = {
    create: jest.fn(),
    findById: jest.fn(),
    findMany: jest.fn(),
  };
  const events = { publish: jest.fn() };
  const correlationIdService = { getId: jest.fn().mockReturnValue('corr-1') };

  const service = new {{FeatureName}}Service(
    repository as never,
    events as never,
    correlationIdService as never,
  );

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('creates and publishes an event', async () => {
    const now = new Date();
    repository.create.mockResolvedValue({
      id: '11111111-1111-1111-1111-111111111111',
      title: 'Demo',
      description: '',
      status: 'open',
      createdAt: now,
      updatedAt: now,
    });

    const result = await service.create({ title: 'Demo', description: '' });

    expect(result.title).toBe('Demo');
    expect(events.publish).toHaveBeenCalled();
  });
});

import { Injectable } from '@nestjs/common';
import { CorrelationIdService } from '@repo/common';
import { EventPublisher } from '../../infrastructure/events/event.publisher';
import type {
  Create{{FeatureName}}Model,
  {{FeatureName}}Model,
} from './models/{{featureName}}.model';
import { {{FeatureName}}Repository } from './{{featureName}}.repository';

@Injectable()
export class {{FeatureName}}Service {
  constructor(
    private readonly repository: {{FeatureName}}Repository,
    private readonly events: EventPublisher,
    private readonly correlationIdService: CorrelationIdService,
  ) {}

  async create(input: Create{{FeatureName}}Model): Promise<{{FeatureName}}Model> {
    const created = await this.repository.create(input);
    await this.events.publish('{{featureName}}.created', {
      eventId: created.id,
      {{featureName}}Id: created.id,
      title: created.title,
      occurredAt: created.createdAt.toISOString(),
      correlationId: this.correlationIdService.getId(),
    });
    return this.toModel(created);
  }

  async getById(id: string): Promise<{{FeatureName}}Model> {
    const item = await this.repository.findById(id);
    if (!item) {
      throw new Error('{{FeatureName}} not found');
    }
    return this.toModel(item);
  }

  async list(): Promise<{{FeatureName}}Model[]> {
    const items = await this.repository.findMany();
    return items.map((item) => this.toModel(item));
  }

  private toModel(item: {
    id: string;
    title: string;
    description: string;
    createdAt: Date;
    updatedAt: Date;
  }): {{FeatureName}}Model {
    return {
      id: item.id,
      title: item.title,
      description: item.description,
      createdAt: item.createdAt.toISOString(),
      updatedAt: item.updatedAt.toISOString(),
    };
  }
}

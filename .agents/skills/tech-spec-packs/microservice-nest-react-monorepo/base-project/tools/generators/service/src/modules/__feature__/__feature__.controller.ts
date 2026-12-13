import { Controller, UsePipes } from '@nestjs/common';
import { GrpcMethod } from '@nestjs/microservices';
import { createZodDto, RpcZodValidationPipe } from '@repo/nest-dto';
import { create{{FeatureName}}Schema } from './models/create-{{featureName}}.schema';
import {
  toCreate{{FeatureName}}Model,
  to{{FeatureName}}Message,
} from './mappers/{{featureName}}.mapper';
import { {{FeatureName}}Service } from './{{featureName}}.service';

/** Scaffold DTO — replace with import from `@repo/nest-dto` after packaging the schema. */
class Create{{FeatureName}}Dto extends createZodDto(create{{FeatureName}}Schema) {}

@Controller()
@UsePipes(RpcZodValidationPipe)
export class {{FeatureName}}Controller {
  constructor(private readonly {{featureName}}Service: {{FeatureName}}Service) {}

  @GrpcMethod('{{FeatureName}}Service', 'Create{{FeatureName}}')
  async create(data: Create{{FeatureName}}Dto) {
    const result = await this.{{featureName}}Service.create(toCreate{{FeatureName}}Model(data));
    return to{{FeatureName}}Message(result);
  }

  @GrpcMethod('{{FeatureName}}Service', 'Get{{FeatureName}}')
  async get(data: { id: string }) {
    const result = await this.{{featureName}}Service.getById(data.id);
    return to{{FeatureName}}Message(result);
  }

  @GrpcMethod('{{FeatureName}}Service', 'List{{FeatureName}}s')
  async list() {
    const result = await this.{{featureName}}Service.list();
    return { items: result.map(to{{FeatureName}}Message) };
  }
}

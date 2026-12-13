import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';
import type { Create{{FeatureName}}Model } from './models/{{featureName}}.model';

@Injectable()
export class {{FeatureName}}Repository {
  constructor(private readonly prisma: PrismaService) {}

  create(input: Create{{FeatureName}}Model) {
    return this.prisma.{{featureName}}.create({
      data: {
        title: input.title,
        description: input.description ?? '',
      },
    });
  }

  findById(id: string) {
    return this.prisma.{{featureName}}.findUnique({ where: { id } });
  }

  findMany() {
    return this.prisma.{{featureName}}.findMany({ orderBy: { createdAt: 'desc' } });
  }
}

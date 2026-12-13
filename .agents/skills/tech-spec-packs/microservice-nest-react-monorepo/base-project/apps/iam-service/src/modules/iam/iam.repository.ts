import { Injectable } from '@nestjs/common';
import type { User, UserRole } from '../../generated/prisma';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

@Injectable()
export class IamRepository {
  constructor(private readonly prisma: PrismaService) {}

  create(data: { email: string; passwordHash: string; role: UserRole }): Promise<User> {
    return this.prisma.user.create({ data });
  }

  findByEmail(email: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { email } });
  }

  findById(id: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { id } });
  }

  findAdmin(): Promise<User | null> {
    return this.prisma.user.findFirst({ where: { role: 'admin' } });
  }
}

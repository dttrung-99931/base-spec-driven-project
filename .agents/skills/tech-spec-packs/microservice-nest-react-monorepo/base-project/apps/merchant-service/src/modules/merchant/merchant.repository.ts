import { Injectable } from '@nestjs/common';
import type { ApplicationStatus, MerchantApplication } from '../../generated/prisma';
import { PrismaService } from '../../infrastructure/prisma/prisma.service';

@Injectable()
export class MerchantRepository {
  constructor(private readonly prisma: PrismaService) {}

  create(data: {
    userId: string;
    storeName: string;
    description: string;
    phone: string;
    address: string;
    status: ApplicationStatus;
  }): Promise<MerchantApplication> {
    return this.prisma.merchantApplication.create({ data });
  }

  findByUserId(userId: string): Promise<MerchantApplication | null> {
    return this.prisma.merchantApplication.findUnique({ where: { userId } });
  }

  findById(id: string): Promise<MerchantApplication | null> {
    return this.prisma.merchantApplication.findUnique({ where: { id } });
  }

  findMany(status?: ApplicationStatus, pageSize = 50): Promise<MerchantApplication[]> {
    return this.prisma.merchantApplication.findMany({
      where: status ? { status } : undefined,
      orderBy: { createdAt: 'desc' },
      take: pageSize,
    });
  }

  update(
    id: string,
    data: Partial<{
      storeName: string;
      description: string;
      phone: string;
      address: string;
      status: ApplicationStatus;
      rejectionReason: string | null;
    }>,
  ): Promise<MerchantApplication> {
    return this.prisma.merchantApplication.update({ where: { id }, data });
  }
}

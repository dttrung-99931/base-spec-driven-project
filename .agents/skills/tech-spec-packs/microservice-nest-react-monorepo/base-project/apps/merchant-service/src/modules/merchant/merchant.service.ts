import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CorrelationIdService } from '@packages/common';
import {
  MERCHANT_APPLICATION_APPROVED_EVENT,
  MERCHANT_APPLICATION_REJECTED_EVENT,
  MERCHANT_APPLICATION_SUBMITTED_EVENT,
} from '@packages/contracts';
import type { ApplicationStatus, MerchantApplication } from '../../generated/prisma';
import { EventPublisher } from '../../infrastructure/events/event.publisher';
import { MerchantRepository } from './merchant.repository';
import type {
  ApplicationStatusModel,
  ListApplicationsResultModel,
  MerchantApplicationModel,
  RejectApplicationModel,
  SubmitApplicationModel,
} from './models/merchant.model';

@Injectable()
export class MerchantService {
  constructor(
    private readonly repository: MerchantRepository,
    private readonly events: EventPublisher,
    private readonly correlationIdService: CorrelationIdService,
  ) {}

  async submit(input: SubmitApplicationModel): Promise<MerchantApplicationModel> {
    const existing = await this.repository.findByUserId(input.userId);
    let application: MerchantApplication;

    if (!existing) {
      application = await this.repository.create({
        ...input,
        status: 'pending',
      });
    } else if (existing.status === 'rejected' || existing.status === 'draft') {
      application = await this.repository.update(existing.id, {
        storeName: input.storeName,
        description: input.description,
        phone: input.phone,
        address: input.address,
        status: 'pending',
        rejectionReason: null,
      });
    } else if (existing.status === 'pending' || existing.status === 'approved') {
      application = existing;
    } else {
      throw new BadRequestException(`Cannot submit from status ${existing.status}`);
    }

    await this.publish(MERCHANT_APPLICATION_SUBMITTED_EVENT, application);
    return this.toModel(application);
  }

  async getMyApplication(userId: string): Promise<MerchantApplicationModel> {
    const application = await this.repository.findByUserId(userId);
    if (!application) {
      throw new NotFoundException('Application not found');
    }
    return this.toModel(application);
  }

  async list(status?: ApplicationStatusModel, pageSize = 50): Promise<ListApplicationsResultModel> {
    const parsed = this.parseStatus(status) ?? 'pending';
    const applications = await this.repository.findMany(parsed, pageSize);
    return { applications: applications.map((item) => this.toModel(item)) };
  }

  async approve(id: string): Promise<MerchantApplicationModel> {
    const application = await this.repository.findById(id);
    if (!application) {
      throw new NotFoundException('Application not found');
    }
    if (application.status === 'approved') {
      return this.toModel(application);
    }
    if (application.status !== 'pending') {
      throw new BadRequestException(`Cannot approve from status ${application.status}`);
    }
    const updated = await this.repository.update(id, {
      status: 'approved',
      rejectionReason: null,
    });
    await this.publish(MERCHANT_APPLICATION_APPROVED_EVENT, updated);
    return this.toModel(updated);
  }

  async reject(input: RejectApplicationModel): Promise<MerchantApplicationModel> {
    if (!input.reason?.trim()) {
      throw new BadRequestException('Rejection reason is required');
    }
    const application = await this.repository.findById(input.id);
    if (!application) {
      throw new NotFoundException('Application not found');
    }
    if (application.status === 'rejected') {
      return this.toModel(application);
    }
    if (application.status !== 'pending') {
      throw new BadRequestException(`Cannot reject from status ${application.status}`);
    }
    const updated = await this.repository.update(input.id, {
      status: 'rejected',
      rejectionReason: input.reason.trim(),
    });
    await this.publish(MERCHANT_APPLICATION_REJECTED_EVENT, updated);
    return this.toModel(updated);
  }

  private parseStatus(status?: string): ApplicationStatus | undefined {
    if (!status) return undefined;
    if (['draft', 'pending', 'approved', 'rejected'].includes(status)) {
      return status as ApplicationStatus;
    }
    return undefined;
  }

  private async publish(channel: string, application: MerchantApplication): Promise<void> {
    const eventStatus =
      application.status === 'pending' ||
      application.status === 'approved' ||
      application.status === 'rejected'
        ? application.status
        : 'pending';

    await this.events.publish(channel, {
      applicationId: application.id,
      userId: application.userId,
      storeName: application.storeName,
      status: eventStatus,
      rejectionReason: application.rejectionReason ?? undefined,
      occurredAt: new Date().toISOString(),
      correlationId: this.correlationIdService.getId(),
    });
  }

  private toModel(application: MerchantApplication): MerchantApplicationModel {
    return {
      id: application.id,
      userId: application.userId,
      storeName: application.storeName,
      description: application.description,
      phone: application.phone,
      address: application.address,
      status: application.status as ApplicationStatusModel,
      rejectionReason: application.rejectionReason ?? '',
      createdAt: application.createdAt.toISOString(),
      updatedAt: application.updatedAt.toISOString(),
    };
  }
}

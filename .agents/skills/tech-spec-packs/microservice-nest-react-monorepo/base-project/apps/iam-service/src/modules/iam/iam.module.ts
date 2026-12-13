import { Module } from '@nestjs/common';
import { IamController } from './iam.controller';
import { IamRepository } from './iam.repository';
import { IamService } from './iam.service';

@Module({
  controllers: [IamController],
  providers: [IamService, IamRepository],
})
export class IamModule {}

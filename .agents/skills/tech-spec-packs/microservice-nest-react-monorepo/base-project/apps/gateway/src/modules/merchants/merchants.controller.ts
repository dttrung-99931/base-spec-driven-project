import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import {
  ListMerchantApplicationsQueryDto,
  RejectMerchantApplicationDto,
  SubmitMerchantApplicationDto,
} from '@packages/nest-dto';
import { CurrentUser } from '../../auth/current-user.decorator';
import type { AuthUser } from '../../auth/auth-user';
import { Roles } from '../../auth/roles.decorator';
import { MerchantsGatewayService } from './merchants.service';

@Controller()
export class MerchantsController {
  constructor(private readonly merchantsService: MerchantsGatewayService) {}

  @Roles('merchant')
  @Post('merchants/applications')
  submit(@CurrentUser() user: AuthUser, @Body() body: SubmitMerchantApplicationDto) {
    return this.merchantsService.submit(user.userId, body);
  }

  @Roles('merchant')
  @Get('merchants/applications/me')
  getMine(@CurrentUser() user: AuthUser) {
    return this.merchantsService.getMine(user.userId);
  }

  @Roles('admin')
  @Get('admin/merchant-applications')
  list(@Query() query: ListMerchantApplicationsQueryDto) {
    return this.merchantsService.list(query.status);
  }

  @Roles('admin')
  @Post('admin/merchant-applications/:id/approve')
  approve(@Param('id') id: string) {
    return this.merchantsService.approve(id);
  }

  @Roles('admin')
  @Post('admin/merchant-applications/:id/reject')
  reject(@Param('id') id: string, @Body() body: RejectMerchantApplicationDto) {
    return this.merchantsService.reject(id, body.reason);
  }
}

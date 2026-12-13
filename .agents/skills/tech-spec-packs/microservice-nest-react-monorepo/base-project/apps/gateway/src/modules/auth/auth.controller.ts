import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { LoginRequestDto, RegisterRequestDto } from '@packages/nest-dto';
import { Public } from '../../auth/public.decorator';
import { AuthGatewayService } from './auth.service';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthGatewayService) {}

  @Public()
  @Post('register')
  register(@Body() body: RegisterRequestDto) {
    return this.authService.register(body);
  }

  @Public()
  @Post('login')
  @HttpCode(200)
  login(@Body() body: LoginRequestDto) {
    return this.authService.login(body);
  }

  @Public()
  @Post('logout')
  @HttpCode(204)
  logout(): void {
    // JWT is stateless; client clears storage.
  }
}

import {
  ConflictException,
  Injectable,
  type OnModuleInit,
  UnauthorizedException,
} from '@nestjs/common';
import { AppLogger } from '@packages/common';
import type { User, UserRole } from '../../generated/prisma';
import * as bcrypt from 'bcrypt';
import * as jwt from 'jsonwebtoken';
import { env } from '../../infrastructure/env';
import { IamRepository } from './iam.repository';
import type {
  LoginModel,
  LoginResultModel,
  RegisterModel,
  RegisterResultModel,
  UserRoleModel,
  ValidateTokenResultModel,
} from './models/iam.model';

export type JwtPayload = {
  sub: string;
  email: string;
  role: UserRole;
};

@Injectable()
export class IamService implements OnModuleInit {
  constructor(
    private readonly repository: IamRepository,
    private readonly logger: AppLogger,
  ) {}

  async onModuleInit(): Promise<void> {
    await this.seedAdmin();
  }

  async register(input: RegisterModel): Promise<RegisterResultModel> {
    const email = input.email.toLowerCase().trim();
    const existing = await this.repository.findByEmail(email);
    if (existing) {
      throw new ConflictException('Email already registered');
    }

    const role = this.resolveRegisterRole(input.role);
    const passwordHash = await bcrypt.hash(input.password, 10);
    const user = await this.repository.create({ email, passwordHash, role });
    return {
      userId: user.id,
      email: user.email,
      role: user.role as UserRoleModel,
    };
  }

  async login(input: LoginModel): Promise<LoginResultModel> {
    const email = input.email.toLowerCase().trim();
    const user = await this.repository.findByEmail(email);
    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const ok = await bcrypt.compare(input.password, user.passwordHash);
    if (!ok) {
      throw new UnauthorizedException('Invalid credentials');
    }

    return {
      userId: user.id,
      email: user.email,
      role: user.role as UserRoleModel,
      token: this.signToken(user),
    };
  }

  validateToken(token: string): ValidateTokenResultModel {
    try {
      const payload = jwt.verify(token, env.JWT_SECRET) as JwtPayload;
      return {
        userId: payload.sub,
        email: payload.email,
        role: payload.role as UserRoleModel,
        valid: true,
      };
    } catch {
      return {
        userId: '',
        email: '',
        role: '',
        valid: false,
      };
    }
  }

  private async seedAdmin(): Promise<void> {
    const existing = await this.repository.findAdmin();
    if (existing) {
      return;
    }
    const passwordHash = await bcrypt.hash(env.ADMIN_PASSWORD, 10);
    await this.repository.create({
      email: env.ADMIN_EMAIL.toLowerCase().trim(),
      passwordHash,
      role: 'admin',
    });
    this.logger.log(`Seeded admin user ${env.ADMIN_EMAIL}`);
  }

  private resolveRegisterRole(role?: string): UserRole {
    if (!role || role === 'merchant') {
      return 'merchant';
    }
    if (role === 'customer') {
      return 'customer';
    }
    return 'merchant';
  }

  private signToken(user: User): string {
    const payload: JwtPayload = {
      sub: user.id,
      email: user.email,
      role: user.role,
    };
    return jwt.sign(payload, env.JWT_SECRET, {
      expiresIn: env.JWT_EXPIRES_IN as jwt.SignOptions['expiresIn'],
    });
  }
}

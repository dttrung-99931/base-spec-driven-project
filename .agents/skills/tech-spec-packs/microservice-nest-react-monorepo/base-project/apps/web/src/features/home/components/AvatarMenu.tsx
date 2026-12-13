import {
  Avatar,
  AvatarFallback,
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@packages/ui';
import { useNavigate } from '@tanstack/react-router';
import type { FC } from 'react';
import { authService } from '../../auth/services/auth.service';
import { useAuth } from '../../../shared/hooks/useAuth';
import { showComingSoon } from '../../../utils/toast';

export const AvatarMenu: FC = () => {
  const { clearLogin } = useAuth();
  const navigate = useNavigate();

  return (
    <DropdownMenu>
      <DropdownMenuTrigger>
        <Avatar>
          <AvatarFallback>U</AvatarFallback>
        </Avatar>
      </DropdownMenuTrigger>
      <DropdownMenuContent>
        <DropdownMenuGroup>
          <DropdownMenuItem onClick={() => showComingSoon()}>Profile</DropdownMenuItem>
          <DropdownMenuItem
            onClick={() => {
              void authService.logout().then(() => {
                clearLogin();
                void navigate({ to: '/login' });
              });
            }}
          >
            Logout
          </DropdownMenuItem>
        </DropdownMenuGroup>
      </DropdownMenuContent>
    </DropdownMenu>
  );
};

import { Horizontal } from '@packages/ui';
import type { FC } from 'react';
import { AvatarMenu } from './AvatarMenu';

export const HomeHeader: FC = () => {
  return (
    <Horizontal className="flex h-14 bg-primary/50 px-4">
      <div className="flex-1" />
      <AvatarMenu />
    </Horizontal>
  );
};

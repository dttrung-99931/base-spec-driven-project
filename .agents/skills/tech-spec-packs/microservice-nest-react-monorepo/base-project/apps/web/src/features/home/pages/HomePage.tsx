import { Vertical } from '@packages/ui';
import type { FC } from 'react';
import { HomeHeader } from '../components/HomeHeader';
import { HomeSideBar } from '../components/HomeSideBar';

export const HomePage: FC = () => {
  return (
    <div className="flex h-full w-full">
      <HomeSideBar />
      <Vertical className="min-h-0 flex-1">
        <HomeHeader />
        <div className="min-h-0 flex-1 overflow-hidden p-4">
          <p className="text-sm text-muted-foreground">
            Authenticated home shell. Replace with product features next.
          </p>
        </div>
      </Vertical>
    </div>
  );
};

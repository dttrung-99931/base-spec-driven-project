import type { FC } from 'react';

export const HomeSideBar: FC = () => {
  return (
    <div className="flex h-full w-56 flex-col bg-primary px-4 py-5">
      <span className="text-lg font-medium text-primary-foreground">Home</span>
    </div>
  );
};

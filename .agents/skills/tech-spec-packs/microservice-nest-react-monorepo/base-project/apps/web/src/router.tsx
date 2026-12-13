import { RouterProvider, createRouter } from '@tanstack/react-router';
import type { FC } from 'react';
import { routeTree } from './routeTree.gen';
import { useAuth } from './shared/hooks/useAuth';

export const router = createRouter({
  routeTree,
  context: {
    auth: null,
  },
});

declare module '@tanstack/react-router' {
  interface Register {
    router: typeof router;
  }
}

export const RouterApp: FC = () => {
  const auth = useAuth();
  return (
    <RouterProvider
      router={router}
      context={{
        auth: auth.login,
      }}
    />
  );
};

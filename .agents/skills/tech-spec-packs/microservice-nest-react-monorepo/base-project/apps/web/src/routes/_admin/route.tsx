import { Outlet, createFileRoute, redirect } from '@tanstack/react-router';

export const Route = createFileRoute('/_admin')({
  component: RouteComponent,
  beforeLoad({ context }) {
    if (!context.auth) {
      throw redirect({ to: '/login' });
    }
    if (context.auth.role !== 'admin') {
      throw redirect({
        to: context.auth.role === 'merchant' ? '/merchant/application' : '/',
      });
    }
  },
});

function RouteComponent() {
  return <Outlet />;
}

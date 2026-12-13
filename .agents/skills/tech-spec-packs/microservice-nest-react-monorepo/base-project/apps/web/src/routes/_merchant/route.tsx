import { Outlet, createFileRoute, redirect } from '@tanstack/react-router';

export const Route = createFileRoute('/_merchant')({
  component: RouteComponent,
  beforeLoad({ context }) {
    if (!context.auth) {
      throw redirect({ to: '/login' });
    }
    if (context.auth.role !== 'merchant') {
      throw redirect({ to: context.auth.role === 'admin' ? '/admin/applications' : '/' });
    }
  },
});

function RouteComponent() {
  return <Outlet />;
}

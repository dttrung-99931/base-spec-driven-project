import { createFileRoute, redirect } from '@tanstack/react-router';
import { HomePage } from '../../features/home/pages/HomePage';

export const Route = createFileRoute('/_app/')({
  beforeLoad: ({ context }) => {
    if (context.auth?.role === 'admin') {
      throw redirect({ to: '/admin/applications' });
    }
    if (context.auth?.role === 'merchant') {
      throw redirect({ to: '/merchant/application' });
    }
  },
  component: RouteComponent,
});

function RouteComponent() {
  return <HomePage />;
}

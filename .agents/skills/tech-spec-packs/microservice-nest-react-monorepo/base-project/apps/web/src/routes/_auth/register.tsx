import { createFileRoute, redirect } from '@tanstack/react-router';
import { RegisterPage } from '../../features/auth/pages/RegisterPage';

export const Route = createFileRoute('/_auth/register')({
  component: RouteComponent,
  beforeLoad: ({ context }) => {
    if (context.auth) {
      throw redirect({ to: '/' });
    }
  },
});

function RouteComponent() {
  return <RegisterPage />;
}

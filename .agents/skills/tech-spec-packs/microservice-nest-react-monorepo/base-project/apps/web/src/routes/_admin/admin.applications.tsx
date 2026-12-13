import { createFileRoute } from '@tanstack/react-router';
import { AdminApplicationsPage } from '../../features/admin-merchant-applications/pages/AdminApplicationsPage';

export const Route = createFileRoute('/_admin/admin/applications')({
  component: RouteComponent,
});

function RouteComponent() {
  return <AdminApplicationsPage />;
}

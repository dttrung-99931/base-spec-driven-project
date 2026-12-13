import { createFileRoute } from '@tanstack/react-router';
import { MerchantApplicationPage } from '../../features/merchant-application/pages/MerchantApplicationPage';

export const Route = createFileRoute('/_merchant/merchant/application')({
  component: RouteComponent,
});

function RouteComponent() {
  return <MerchantApplicationPage />;
}

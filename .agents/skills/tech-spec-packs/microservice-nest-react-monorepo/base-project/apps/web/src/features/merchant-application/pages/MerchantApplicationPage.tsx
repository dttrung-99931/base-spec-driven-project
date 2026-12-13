import { Button, Card, Input, Textarea } from '@packages/ui';
import type { FC } from 'react';
import { useAuth } from '../../../shared/hooks/useAuth';
import { useMerchantApplication } from '../hooks/useMerchantApplication';

export const MerchantApplicationPage: FC = () => {
  const { login, clearLogin } = useAuth();
  const { application, isLoadingApplication, form, isSubmitting } =
    useMerchantApplication();

  const canSubmit =
    !application || application.status === 'rejected' || application.status === 'draft';

  return (
    <div className="mx-auto flex max-w-xl flex-col gap-4 p-6">
      <div className="flex items-center justify-between">
        <h1 className="text-xl font-medium">Merchant application</h1>
        <Button
          variant="outline"
          onClick={() => {
            clearLogin();
            window.location.href = '/login';
          }}
        >
          Logout ({login?.email})
        </Button>
      </div>

      {isLoadingApplication ? <p>Loading…</p> : null}

      {application ? (
        <Card className="space-y-2 p-4">
          <p>
            <span className="font-medium">Status:</span> {application.status}
          </p>
          <p>
            <span className="font-medium">Store:</span> {application.storeName}
          </p>
          {application.status === 'rejected' && application.rejectionReason ? (
            <p className="text-destructive">
              Rejection reason: {application.rejectionReason}
            </p>
          ) : null}
          {application.status === 'approved' ? (
            <p className="text-sm text-muted-foreground">
              Your store is approved. Product management comes next.
            </p>
          ) : null}
        </Card>
      ) : null}

      {canSubmit ? (
        <Card className="p-4">
          <h2 className="mb-3 font-medium">
            {application?.status === 'rejected' ? 'Resubmit application' : 'Submit store profile'}
          </h2>
          <form
            className="flex flex-col gap-3"
            onSubmit={(e) => {
              e.preventDefault();
              void form.handleSubmit();
            }}
          >
            <form.Field name="storeName">
              {(field) => (
                <Input
                  placeholder="Store name"
                  value={field.state.value}
                  onChange={(e) => field.handleChange(e.target.value)}
                />
              )}
            </form.Field>
            <form.Field name="description">
              {(field) => (
                <Textarea
                  placeholder="Description"
                  value={field.state.value}
                  onChange={(e) => field.handleChange(e.target.value)}
                />
              )}
            </form.Field>
            <form.Field name="phone">
              {(field) => (
                <Input
                  placeholder="Phone"
                  value={field.state.value}
                  onChange={(e) => field.handleChange(e.target.value)}
                />
              )}
            </form.Field>
            <form.Field name="address">
              {(field) => (
                <Input
                  placeholder="Address"
                  value={field.state.value}
                  onChange={(e) => field.handleChange(e.target.value)}
                />
              )}
            </form.Field>
            <Button type="submit" isLoading={isSubmitting}>
              Submit
            </Button>
          </form>
        </Card>
      ) : null}
    </div>
  );
};

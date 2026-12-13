import { Button, Card, Input } from '@packages/ui';
import { useQueryClient } from '@tanstack/react-query';
import { useState, type FC } from 'react';
import { useAppMutation } from '../../../shared/hooks/base/useAppMutation';
import { useAppQuery } from '../../../shared/hooks/base/useAppQuery';
import { useAuth } from '../../../shared/hooks/useAuth';
import type { MerchantApplicationModel } from '../../merchant-application/models/application.model';
import { adminApplicationsService } from '../services/admin-applications.service';

export const AdminApplicationsPage: FC = () => {
  const { login, clearLogin } = useAuth();
  const queryClient = useQueryClient();
  const [rejectReasons, setRejectReasons] = useState<Record<string, string>>({});

  const listQuery = useAppQuery<MerchantApplicationModel[]>({
    queryKey: ['admin-applications', 'pending'],
    queryFn: () => adminApplicationsService.list('pending'),
  });

  const approveMutation = useAppMutation<string, MerchantApplicationModel>({
    mutationFn: (id) => adminApplicationsService.approve(id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['admin-applications'] });
    },
  });

  const rejectMutation = useAppMutation<
    { id: string; reason: string },
    MerchantApplicationModel
  >({
    mutationFn: ({ id, reason }) => adminApplicationsService.reject(id, reason),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['admin-applications'] });
    },
  });

  return (
    <div className="mx-auto flex max-w-3xl flex-col gap-4 p-6">
      <div className="flex items-center justify-between">
        <h1 className="text-xl font-medium">Pending merchant applications</h1>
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

      {listQuery.isLoading ? <p>Loading…</p> : null}
      {!listQuery.isLoading && (listQuery.data?.length ?? 0) === 0 ? (
        <p className="text-sm text-muted-foreground">No pending applications.</p>
      ) : null}

      {(listQuery.data ?? []).map((app) => (
        <Card key={app.id} className="space-y-3 p-4">
          <div>
            <p className="font-medium break-all">{app.storeName}</p>
            <p className="text-sm text-muted-foreground break-all">{app.description}</p>
            <p className="text-sm">
              {app.phone} · {app.address}
            </p>
          </div>
          <div className="flex flex-col gap-2 sm:flex-row sm:items-center">
            <Button
              onClick={() => approveMutation.mutate(app.id)}
              isLoading={approveMutation.isLoading}
            >
              Approve
            </Button>
            <Input
              className="flex-1"
              placeholder="Rejection reason"
              value={rejectReasons[app.id] ?? ''}
              onChange={(e) =>
                setRejectReasons((prev) => ({ ...prev, [app.id]: e.target.value }))
              }
            />
            <Button
              variant="destructive"
              onClick={() =>
                rejectMutation.mutate({
                  id: app.id,
                  reason: rejectReasons[app.id] ?? '',
                })
              }
              isLoading={rejectMutation.isLoading}
            >
              Reject
            </Button>
          </div>
        </Card>
      ))}
    </div>
  );
};

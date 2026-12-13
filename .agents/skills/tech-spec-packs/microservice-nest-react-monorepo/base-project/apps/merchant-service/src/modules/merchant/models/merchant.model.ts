export type ApplicationStatusModel = 'draft' | 'pending' | 'approved' | 'rejected';

export type SubmitApplicationModel = {
  userId: string;
  storeName: string;
  description: string;
  phone: string;
  address: string;
};

export type MerchantApplicationModel = {
  id: string;
  userId: string;
  storeName: string;
  description: string;
  phone: string;
  address: string;
  status: ApplicationStatusModel;
  rejectionReason: string;
  createdAt: string;
  updatedAt: string;
};

export type ListApplicationsModel = {
  status?: ApplicationStatusModel;
  pageSize?: number;
};

export type ApproveApplicationModel = {
  id: string;
};

export type RejectApplicationModel = {
  id: string;
  reason: string;
};

export type ListApplicationsResultModel = {
  applications: MerchantApplicationModel[];
};

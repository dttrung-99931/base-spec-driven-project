import axios, { AxiosError, type AxiosResponse } from 'axios';
import { showErrorToast } from '../../utils/toast';
import { ApiError } from '../errors/api-error';
import { storageService } from '../services/storage.service';

const axiosInstance = axios.create({
  baseURL: import.meta.env.VITE_API_URL || '/api',
});

axiosInstance.interceptors.request.use((request) => {
  const login = storageService.getLogin();
  if (login?.token) {
    request.headers.Authorization = `Bearer ${login.token}`;
  }
  return request;
});

axiosInstance.interceptors.response.use(
  (response: AxiosResponse) => response.data,
  async (error: AxiosError<{ message?: string }>) => {
    if (error.response?.status === 401) {
      storageService.removeLogin();
      const { router } = await import('../../router');
      await router.navigate({ to: '/login' });
      showErrorToast('Login session expired. Please login again.');
    } else if (error.code === 'ERR_NETWORK') {
      showErrorToast('Network error. Please try again.');
    } else {
      showErrorToast(error.response?.data?.message ?? 'Unexpected error occurred.');
    }
    throw new ApiError(
      error.response?.data?.message ?? error.message,
      error.response?.status ?? 500,
    );
  },
);

export default axiosInstance;

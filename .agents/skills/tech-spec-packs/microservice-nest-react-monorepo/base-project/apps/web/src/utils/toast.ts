import { toast } from 'react-toastify';

type ToastType = 'default' | 'success' | 'error' | 'warning';

function showToast(
  message: string,
  options: { type: ToastType; autoCloseSecs: number } = {
    type: 'success',
    autoCloseSecs: 3,
  },
) {
  toast(message, {
    type: options.type,
    autoClose: options.autoCloseSecs * 1000,
    hideProgressBar: true,
  });
}

export function showErrorToast(message: string, autoCloseSecs = 3) {
  showToast(message, { type: 'error', autoCloseSecs });
}

export function showComingSoon(autoCloseSecs = 3) {
  showToast('Coming Soon!', { type: 'default', autoCloseSecs });
}

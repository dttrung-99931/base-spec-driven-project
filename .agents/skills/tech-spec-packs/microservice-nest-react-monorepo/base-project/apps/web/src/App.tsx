import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ToastContainer } from 'react-toastify';
import 'react-toastify/dist/ReactToastify.css';
import { RouterApp } from './router';
import { AuthProvider } from './shared/hooks/useAuth';

const queryClient = new QueryClient();

export function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <RouterApp />
        <ToastContainer />
      </AuthProvider>
    </QueryClientProvider>
  );
}

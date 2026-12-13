import React, { createContext, useCallback, useState } from 'react';
import type { LoginModel } from '../../features/auth/models/login.model';
import { storageService } from '../services/storage.service';

type AuthContextType = {
  login: LoginModel | null;
  setLogin: (auth: LoginModel) => void;
  clearLogin: () => void;
};

const AuthContext = createContext<AuthContextType>({
  login: null,
  setLogin: () => undefined,
  clearLogin: () => undefined,
});

type AuthProviderProps = {
  children: React.ReactNode;
};

export const AuthProvider = ({ children }: AuthProviderProps) => {
  const [auth, setAuth] = useState<LoginModel | null>(storageService.getLogin());

  const setLogin = useCallback((login: LoginModel) => {
    setAuth(login);
    storageService.setLogin(login);
  }, []);

  const clearLogin = useCallback(() => {
    setAuth(null);
    storageService.removeLogin();
  }, []);

  return (
    <AuthContext.Provider
      value={{
        login: auth,
        setLogin,
        clearLogin,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export function useAuth() {
  return React.useContext(AuthContext);
}

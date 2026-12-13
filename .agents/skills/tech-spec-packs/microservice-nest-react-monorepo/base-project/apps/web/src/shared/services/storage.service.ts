import type { LoginModel } from '../../features/auth/models/login.model';

export const STORAGE_KEYS = {
  KEY_LOGIN: 'login',
  KEY_DEVICE_UUID: 'device_uuid',
} as const;

class StorageService {
  getLogin(): LoginModel | null {
    const login = localStorage.getItem(STORAGE_KEYS.KEY_LOGIN);
    return login ? (JSON.parse(login) as LoginModel) : null;
  }

  setLogin(login: LoginModel): void {
    localStorage.setItem(STORAGE_KEYS.KEY_LOGIN, JSON.stringify(login));
  }

  removeLogin(): void {
    localStorage.removeItem(STORAGE_KEYS.KEY_LOGIN);
  }

  getDeviceUUID(): string {
    let deviceUUID = localStorage.getItem(STORAGE_KEYS.KEY_DEVICE_UUID);
    if (!deviceUUID) {
      deviceUUID = crypto.randomUUID();
      localStorage.setItem(STORAGE_KEYS.KEY_DEVICE_UUID, deviceUUID);
    }
    return deviceUUID;
  }
}

export const storageService = new StorageService();

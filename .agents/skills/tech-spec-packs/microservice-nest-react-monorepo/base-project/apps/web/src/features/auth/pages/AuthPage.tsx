import { Card } from '@packages/ui';
import { Link } from '@tanstack/react-router';
import type { FC } from 'react';
import { LoginForm } from '../components/LoginForm';

export const AuthPage: FC = () => {
  return (
    <div className="flex h-full items-center justify-center">
      <Card className="w-80 p-8 shadow-md">
        <h1 className="mb-4 text-lg font-medium">Sign in</h1>
        <LoginForm />
        <p className="mt-4 text-sm text-muted-foreground">
          New merchant?{' '}
          <Link to="/register" className="text-primary underline">
            Register
          </Link>
        </p>
      </Card>
    </div>
  );
};

import { Card } from '@packages/ui';
import { Link } from '@tanstack/react-router';
import type { FC } from 'react';
import { RegisterForm } from '../components/RegisterForm';

export const RegisterPage: FC = () => {
  return (
    <div className="flex h-full items-center justify-center">
      <Card className="w-80 p-8 shadow-md">
        <h1 className="mb-4 text-lg font-medium">Merchant register</h1>
        <RegisterForm />
        <p className="mt-4 text-sm text-muted-foreground">
          Already have an account?{' '}
          <Link to="/login" className="text-primary underline">
            Sign in
          </Link>
        </p>
      </Card>
    </div>
  );
};

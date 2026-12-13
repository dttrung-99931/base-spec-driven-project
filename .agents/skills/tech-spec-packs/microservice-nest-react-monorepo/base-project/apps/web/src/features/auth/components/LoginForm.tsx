import { Button, Input } from '@packages/ui';
import type { FC } from 'react';
import { useLoginForm } from '../hooks/useLoginForm';

export const LoginForm: FC = () => {
  const { form, isLoading } = useLoginForm();

  return (
    <form
      className="flex flex-col gap-4"
      onSubmit={(e) => {
        e.stopPropagation();
        e.preventDefault();
        void form.handleSubmit();
      }}
    >
      <form.Field name="email">
        {(field) => (
          <Input
            value={field.state.value}
            onChange={(e) => field.handleChange(e.target.value)}
            onBlur={field.handleBlur}
            type="email"
            placeholder="Email"
            autoComplete="email"
          />
        )}
      </form.Field>

      <form.Field name="password">
        {(field) => (
          <Input
            value={field.state.value}
            onChange={(e) => field.handleChange(e.target.value)}
            onBlur={field.handleBlur}
            type="password"
            placeholder="Password"
            autoComplete="current-password"
          />
        )}
      </form.Field>

      <form.Subscribe selector={(state) => state.canSubmit && state.isDirty}>
        {(canSubmit) => (
          <Button disabled={!canSubmit} isLoading={isLoading} type="submit">
            Login
          </Button>
        )}
      </form.Subscribe>
    </form>
  );
};

import {
  useForm,
  type FormApi,
  type ReactFormExtendedApi,
  type StandardSchemaV1,
} from '@tanstack/react-form';

export function useAppForm<TForm>({
  schema,
  defaultValues,
  onSubmit,
}: UseFormParams<TForm>): UseFormResult<TForm> {
  const form = useForm({
    validators: {
      onChange: schema,
    },
    defaultValues: defaultValues as TForm,
    onSubmit: ({ value, formApi }) => {
      onSubmit?.({ value, form: formApi as AppFormApi<TForm> });
    },
  });

  return { form: form as AppForm<TForm> };
}

export interface UseFormParams<TForm> {
  schema: StandardSchemaV1<TForm>;
  defaultValues: TForm;
  onSubmit?: (args: { value: TForm; form: AppFormApi<TForm> }) => void;
}

/* TanStack Form exposes a large generic arity; keep app-facing types readable. */
/* eslint-disable @typescript-eslint/no-explicit-any */
type AppFormApi<TForm> = FormApi<TForm, any, any, any, any, any, any, any, any, any, any, any>;

type AppForm<TForm> = ReactFormExtendedApi<
  TForm,
  any,
  any,
  any,
  any,
  any,
  any,
  any,
  any,
  any,
  any,
  any
>;
/* eslint-enable @typescript-eslint/no-explicit-any */

export interface UseFormResult<TForm> {
  form: AppForm<TForm>;
  isLoading?: boolean;
}

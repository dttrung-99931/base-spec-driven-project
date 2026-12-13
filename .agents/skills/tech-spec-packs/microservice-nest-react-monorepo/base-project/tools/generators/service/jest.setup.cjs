process.env.NODE_ENV ??= 'test';
process.env.{{FEATURE_NAME}}_DATABASE_URL ??=
  'postgresql://{{featureName}}:{{featureName}}@localhost:5432/{{featureName}}?schema=public';
process.env.REDIS_URL ??= 'redis://localhost:6379';
process.env.{{FEATURE_NAME}}_GRPC_HOST ??= '127.0.0.1';
process.env.{{FEATURE_NAME}}_GRPC_PORT ??= '50051';
process.env.{{FEATURE_NAME}}_HTTP_PORT ??= '3001';

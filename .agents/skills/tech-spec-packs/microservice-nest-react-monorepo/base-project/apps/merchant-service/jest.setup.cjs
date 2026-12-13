process.env.NODE_ENV ??= 'test';
process.env.MERCHANT_DATABASE_URL ??=
  'postgresql://merchant:merchant@localhost:5433/merchant?schema=public';
process.env.REDIS_URL ??= 'redis://localhost:6379';
process.env.MERCHANT_GRPC_HOST ??= '127.0.0.1';
process.env.MERCHANT_GRPC_PORT ??= '50052';
process.env.MERCHANT_HTTP_PORT ??= '3002';

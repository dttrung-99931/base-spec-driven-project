process.env.NODE_ENV ??= 'test';
process.env.GATEWAY_HTTP_PORT ??= '3000';
process.env.IAM_GRPC_URL ??= '127.0.0.1:50051';
process.env.MERCHANT_GRPC_URL ??= '127.0.0.1:50052';
process.env.GRPC_TIMEOUT_MS ??= '3000';
process.env.JWT_SECRET ??= 'test-jwt-secret-key!!';
process.env.REDIS_URL ??= 'redis://localhost:6379';

# Prefer building from monorepo root with infra/docker/Dockerfile.
FROM node:22-alpine
WORKDIR /app
COPY . .
CMD ["node", "dist/main.js"]

# Prefer building from monorepo root with infra/docker/Dockerfile --build-arg SERVICE=gateway
FROM node:22-alpine
WORKDIR /app
COPY . .
CMD ["node", "dist/main.js"]

# Multi-stage NestJS service image. Build from monorepo root:
#   docker build -f infra/docker/Dockerfile --build-arg SERVICE=tasks-service .
ARG SERVICE=tasks-service
ARG NODE_VERSION=22

FROM node:${NODE_VERSION}-alpine AS base
RUN corepack enable && corepack prepare pnpm@9.15.0 --activate
WORKDIR /app

FROM base AS deps
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml turbo.json ./
COPY packages ./packages
COPY apps/${SERVICE} ./apps/${SERVICE}
RUN pnpm install --frozen-lockfile --filter @repo/${SERVICE}...

FROM base AS build
COPY --from=deps /app /app
COPY . .
RUN pnpm turbo run build --filter=@repo/${SERVICE}...

FROM node:${NODE_VERSION}-alpine AS runner
RUN addgroup -S app && adduser -S app -G app
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build --chown=app:app /app /app
USER app
WORKDIR /app/apps/${SERVICE}
CMD ["node", "dist/main.js"]

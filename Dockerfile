# Multi-stage Strapi 5 (TypeScript) image for Dokploy.
# Secrets are injected at container runtime only — not as build ARGs.

FROM node:20-alpine AS deps
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    gcc \
    autoconf \
    automake \
    zlib-dev \
    libpng-dev \
    nasm \
    vips-dev
WORKDIR /opt/app
COPY package.json package-lock.json .npmrc ./
RUN npm ci

FROM node:20-alpine AS build
RUN apk add --no-cache vips-dev
WORKDIR /opt/app
COPY --from=deps /opt/app/node_modules ./node_modules
COPY . .

# Placeholder values so `strapi build` can load config. They live only in this
# stage and are not the production secrets (those come from Dokploy at runtime).
ENV NODE_ENV=production \
    APP_KEYS="build,placeholder" \
    API_TOKEN_SALT=build-placeholder \
    ADMIN_JWT_SECRET=build-placeholder \
    TRANSFER_TOKEN_SALT=build-placeholder \
    JWT_SECRET=build-placeholder \
    ENCRYPTION_KEY=build-placeholder \
    DATABASE_CLIENT=postgres

# --max-old-space-size limits Node's heap so it doesn't OOM-crash on
# memory-constrained build hosts. `strapi build` (a TS project) compiles
# config/*.ts and src/**/*.ts into dist/, alongside the admin panel bundle
# under dist/build. The runner stage must copy from dist, not from the
# original config/src folders, or Strapi will fail to load config at runtime
# ("Config file not loaded ... must be .js,.json").
RUN NODE_OPTIONS="--max-old-space-size=3072" npm run build \
    && npm prune --omit=dev \
    && npm cache clean --force \
    && rm -rf node_modules/better-sqlite3 \
    && find node_modules -type f \( -name "*.md" -o -name "CHANGELOG*" \) -delete

FROM node:20-alpine AS runner
RUN apk add --no-cache vips
WORKDIR /opt/app
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=1337

COPY --from=build --chown=node:node /opt/app/package.json ./
COPY --from=build --chown=node:node /opt/app/server.js ./
COPY --from=build --chown=node:node /opt/app/tsconfig.json ./
COPY --from=build --chown=node:node /opt/app/node_modules ./node_modules
COPY --from=build --chown=node:node /opt/app/public ./public
# Compiled output: dist/config, dist/src, dist/build (admin panel), plus the
# top-level dist/*.js entrypoints (index.js, server.js, etc.) that
# `strapi start` expects.
COPY --from=build --chown=node:node /opt/app/dist ./dist

RUN mkdir -p /opt/app/public/uploads /opt/app/.tmp /opt/app/database/migrations \
    && chown -R node:node /opt/app/public/uploads /opt/app/.tmp /opt/app/database

USER node
EXPOSE 1337
CMD ["npm", "run", "start"]
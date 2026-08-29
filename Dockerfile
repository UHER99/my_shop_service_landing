# Multi-stage Strapi 5 image for Dokploy.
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
# memory-constrained build hosts (e.g. 1-2GB RAM droplets). Swap covers the
# rest of what npm/webpack need during the admin panel build.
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
COPY --from=build --chown=node:node /opt/app/node_modules ./node_modules
COPY --from=build --chown=node:node /opt/app/dist ./dist
COPY --from=build --chown=node:node /opt/app/public ./public
COPY --from=build --chown=node:node /opt/app/config ./config
COPY --from=build --chown=node:node /opt/app/src/api ./src/api
COPY --from=build --chown=node:node /opt/app/src/components ./src/components
COPY --from=build --chown=node:node /opt/app/src/index.ts ./src/index.ts

RUN mkdir -p /opt/app/public/uploads /opt/app/.tmp \
    && chown -R node:node /opt/app/public/uploads /opt/app/.tmp

USER node
EXPOSE 1337
CMD ["npm", "run", "start"]
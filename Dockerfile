# syntax=docker/dockerfile:1
# --- Build : minifie le site dans dist/ (esbuild, dépendance de dev) ----------
FROM oven/bun:1.4.5-alpine AS build
WORKDIR /app
COPY package.json ./
RUN bun install
COPY . .
RUN bun run build

# --- Image finale : dist/ + dépendances de production, sans root --------------
FROM oven/bun:1.4.5-alpine
RUN apk upgrade --no-cache
WORKDIR /app
ENV NODE_ENV=production
COPY package.json ./
RUN bun install --production
COPY --from=build /app/dist ./dist
COPY scripts/start-built.mjs ./scripts/start-built.mjs
USER bun
EXPOSE 3001
CMD ["bun", "run", "start"]

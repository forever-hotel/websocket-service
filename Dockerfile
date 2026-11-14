# syntax=docker/dockerfile:1
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,id=websocket-npm,target=/root/.npm,sharing=locked \
    npm ci --ignore-scripts --no-audit --no-fund --prefer-offline
COPY tsconfig.json tsconfig.build.json nest-cli.json ./
COPY src ./src
RUN npm run build

FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production PORT=8081
COPY package.json package-lock.json ./
RUN --mount=type=cache,id=websocket-npm,target=/root/.npm,sharing=locked \
    npm ci --omit=dev --ignore-scripts --no-audit --no-fund --prefer-offline
COPY --from=build --chown=node:node /app/dist ./dist
USER node
EXPOSE 8081
CMD ["node", "dist/main.js"]

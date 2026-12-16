
# Stage 1: build the static files with Node
FROM node:22-alpine AS build

WORKDIR /app

# Copy only the dependency files first so Docker can cache "npm ci"
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build


# Stage 2: serve the files with nginx (runs as a non-root user)
FROM nginx/nginx-unprivileged:1.31-alpine3.24 AS production

# Upgrade Alpine packages to include available security fixes
USER root
RUN apk update && apk upgrade --no-cache

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

# Run nginx as a non-root user
USER nginx

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1

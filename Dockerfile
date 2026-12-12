# Coolify deployment for the GSAP Awwwards cinematic site
# Multi-stage: build with Node, serve static files with Nginx

# ---- Stage 1: Build ----
FROM node:24-alpine AS builder
WORKDIR /app

# Install dependencies (layer cached)
COPY package.json package-lock.json ./
RUN npm ci

# Copy source and build
COPY . .
RUN npm run build

# ---- Stage 2: Serve ----
FROM nginx:alpine
WORKDIR /usr/share/nginx/html

# Remove default nginx static assets
RUN rm -rf ./*

# Copy built site from builder
COPY --from=builder /app/dist .

# Nginx config for SPA + asset caching
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Healthcheck for Coolify
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]

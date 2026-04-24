# Build stage
FROM --platform=$BUILDPLATFORM node:lts-alpine AS builder

# Set working directory
WORKDIR /app

# Define build argument
ARG BUILD_ENV=production
ARG BUILD_APP=vega-client

# Pass the build argument to the environment (optional)
ENV BUILD_ENV=${BUILD_ENV}

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install pnpm
RUN npm install -g pnpm@10.12.4

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy application code
COPY . .

# Build the application
RUN pnpm exec nx run ${BUILD_APP}:build --configuration=${BUILD_ENV}

# Production stage
FROM nginx:alpine-slim

# Copy build output to nginx
COPY --from=builder /app/dist/apps/${BUILD_APP} /usr/share/nginx/html

# Copy Nginx configuration
COPY --from=builder /app/scripts/nginx.conf /etc/nginx/conf.d/default.conf

# Copy nginx configuration (if needed)
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]

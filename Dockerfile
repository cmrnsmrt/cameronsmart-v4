# Use official Node.js image as the base
FROM node:20-alpine AS build

# Set working directory
WORKDIR /app


# Copy package manifests
COPY package.json package-lock.json ./

# Install dependencies
RUN npm ci --ignore-scripts

# Copy the rest of the application code
COPY . .

# Build the app (Vite build)
RUN npm run build

# Production image
FROM node:20-alpine AS prod

RUN addgroup -S nonroot \
    && adduser -S nonroot -G nonroot

USER nonroot

WORKDIR /app

# Copy built assets and necessary files from build stage
COPY --from=build /app/dist ./dist
COPY package.json package-lock.json ./
COPY --from=build /app/vite.config.* ./

# Install all dependencies
RUN npm ci --ignore-scripts

# Expose port (Vite preview default is 4173)
EXPOSE 4173

# Start the app using Vite preview
CMD ["npx", "--ignore-scripts", "vite", "preview", "--port", "4173", "--host", "0.0.0.0"]

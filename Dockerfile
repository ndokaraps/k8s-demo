FROM node:18-alpine

WORKDIR /app

# Copy package files first — Docker caches this layer separately.
# As long as dependencies don't change, npm install won't re-run on rebuilds.
COPY app/package*.json ./
RUN npm install --only=production

# Copy application source
COPY app/server.js .

# APP_VERSION is passed in at build time via --build-arg
# and baked into the image as a permanent environment variable.
# This is the only difference between the v1 and v2 images.
ARG APP_VERSION=v1
ENV APP_VERSION=${APP_VERSION}

ENV PORT=3000
EXPOSE 3000

CMD ["node", "server.js"]
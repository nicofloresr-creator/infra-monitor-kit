# Etapa 1: Instalación completa y compilación de TypeScript
FROM node:20-alpine AS builder
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src ./src
RUN npm run build

# Etapa 2: Ejecución de pruebas unitarias dentro del contenedor
FROM builder AS test
COPY jest.config.js ./
COPY test ./test
CMD ["npm", "test"]

# Etapa 3: Imagen final liviana para producción (sin herramientas de desarrollo)
FROM node:20-alpine AS production
WORKDIR /app
ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY --from=builder /app/dist ./dist
RUN chown -R node:node /app

USER node
CMD ["node", "dist/index.js"]
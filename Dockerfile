# Build del client con Vite (serve anche vite, che è fra le devDependencies).
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

# Produzione: server Node con le sole dipendenze di runtime.
# Il tag node:22-alpine segue l'ultima 22: Coolify fa sempre build --pull,
# quindi un redeploy basta a prendere le correzioni di sicurezza di Node.
FROM node:22-alpine
ENV NODE_ENV=production PORT=3000
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force
COPY server ./server
COPY shared ./shared
# server/index.js legge l'elenco delle stazioni da public/music.
COPY public ./public
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1
CMD ["node", "server/index.js"]

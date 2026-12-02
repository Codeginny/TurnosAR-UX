# API de TurnosAR para el deploy (contexto: carpeta server/)
FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
COPY --from=deploy arranque.js ./arranque.js
ENV NODE_ENV=production PORT=3001
EXPOSE 3001
CMD ["node", "arranque.js"]

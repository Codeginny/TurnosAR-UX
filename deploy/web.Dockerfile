# Frontend de TurnosAR para el deploy (contexto: carpeta client/): compila con Vite y lo sirve nginx,
# que además pasa /api al servidor, así todo queda en el mismo dominio.
FROM node:22-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
ENV VITE_API_URL=/api
RUN npm run build

FROM nginx:alpine
COPY --from=deploy nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80

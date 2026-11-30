FROM node:24-alpine AS build
WORKDIR /build
COPY front/package.json front/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY front/ .
RUN npm run build -- --configuration production

FROM nginx:1.27-alpine
COPY infra/docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /build/dist/browser /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=5s --timeout=3s --retries=12 CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

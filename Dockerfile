# =========================
# Stage 1: Build Flutter Web
# =========================
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY pubspec.* ./

RUN flutter pub get

COPY . .

# API base URL baked into the bundle. "/api/" is same-origin: the ALB routes /api to the Django backend.
ARG BASE_URL=/api/
# The app is served below /admin-app/ on the same ALB as the student site.
ARG BASE_HREF=/admin-app/

RUN flutter build web --release \
    --base-href=$BASE_HREF \
    --dart-define=BASE_URL=$BASE_URL


# =========================
# Stage 2: Nginx
# =========================
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html/admin-app

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

# Stage 1: Build Flutter Web application
FROM plugfox/flutter:3.29.0-standalone AS build

WORKDIR /app

# Copy pubspec files and fetch dependencies
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Copy source code and build for web
COPY . .
RUN flutter build web --release

# Stage 2: Serve Web build with Nginx
FROM nginx:alpine

# Copy custom Nginx configuration
COPY --from=build /app/build/web /usr/share/nginx/html

# Expose HTTP port
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]

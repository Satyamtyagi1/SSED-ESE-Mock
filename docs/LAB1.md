# Lab 1 - Docker Compose, Bridge Network and Nginx

## Objective

Containerize the TaskFlow application using Docker and
Docker Compose, configure a user-defined bridge network,
and expose the application through an Nginx reverse proxy.

## Implemented Components

- React frontend
- Express backend
- PostgreSQL database
- Redis cache
- Nginx reverse proxy
- Docker Compose
- User-defined bridge network
- Persistent PostgreSQL volume

## Configuration Files

- backend/Dockerfile
- frontend/Dockerfile
- frontend/nginx.conf
- docker-compose.yml

## Architecture

Browser
    -> Nginx Frontend (Port 80)
    -> Express Backend (Internal Port 3000)
    -> PostgreSQL (Internal Port 5432)
    -> Redis (Internal Port 6379)

All application containers communicate through app-net.

## Deployment Commands

    docker compose up -d --build
    docker compose ps

## Nginx Configuration Validation

    docker compose exec frontend nginx -t

## Application Health Verification

    curl.exe http://localhost/health

Observed response:

    {"status":"ok","postgres":"ok","redis":"ok"}

## Security and Persistence

- Only frontend port 80 is published.
- Backend, PostgreSQL and Redis use internal networking.
- Database data is stored in a persistent Docker volume.
- Environment variables are supplied using a local .env file.
- Actual credentials are excluded from Git.

## Official Verification

    bash verify.sh -c verify.env --suite lab1

Score: 18/18
Passed: 9
Failed: 0
Skipped: 0

## Written Questions

### Q1. Why is a user-defined bridge network preferred over the default bridge network?

A user-defined bridge network provides automatic DNS
resolution between containers using service names.

It provides better isolation from unrelated containers
and allows services to communicate without publishing
their internal ports to the host.

In TaskFlow, the backend communicates with PostgreSQL
and Redis using their respective service names.

### Q2. Explain how Nginx acts as a reverse proxy and the purpose of forwarding original client headers.

Nginx receives incoming client requests on port 80.

It serves static React frontend files and forwards API
requests to the Express backend on internal port 3000.

The forwarded headers preserve original request information:

- Host: Original requested hostname.
- X-Real-IP: Original client IP address.
- X-Forwarded-For: Client and proxy IP address chain.
- X-Forwarded-Proto: Original HTTP or HTTPS protocol.

These headers support logging, request tracking and
correct backend request processing.

## Conclusion

The application was successfully containerized and
verified with a score of 18 out of 18.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/dockerDesktopLinuxEngine"
}

resource "random_password" "db_password" {
  length  = 24
  special = false
}

resource "random_password" "jwt_secret" {
  length  = 48
  special = false
}

resource "docker_network" "taskflow" {
  name   = "terraform-taskflow-network"
  driver = "bridge"
}

resource "docker_volume" "postgres_data" {
  name = "terraform-taskflow-postgres-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_image" "backend" {
  name         = "localhost:5000/ssed-backend:1.0.0"
  keep_locally = true
}

resource "docker_image" "frontend" {
  name         = "localhost:5000/ssed-frontend:1.0.0"
  keep_locally = true
}

resource "docker_container" "postgres" {
  name    = "terraform-taskflow-postgres"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=taskflow",
    "POSTGRES_USER=taskflow_user",
    "POSTGRES_PASSWORD=${random_password.db_password.result}"
  ]

  networks_advanced {
    name    = docker_network.taskflow.name
    aliases = ["postgres"]
  }

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  upload {
    source = "${path.module}/../backend/db/init.sql"
    file   = "/docker-entrypoint-initdb.d/init.sql"
  }

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U taskflow_user -d taskflow"]
    interval     = "5s"
    timeout      = "5s"
    retries      = 10
    start_period = "10s"
  }

  wait         = true
  wait_timeout = 120

  labels {
    label = "managed-by"
    value = "terraform"
  }
}

resource "docker_container" "redis" {
  name    = "terraform-taskflow-redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.taskflow.name
    aliases = ["redis"]
  }

  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "5s"
    timeout  = "5s"
    retries  = 10
  }

  wait         = true
  wait_timeout = 120

  labels {
    label = "managed-by"
    value = "terraform"
  }
}

resource "docker_container" "backend" {
  name    = "terraform-taskflow-backend"
  image   = docker_image.backend.image_id
  restart = "unless-stopped"

  env = [
    "PORT=3000",
    "DATABASE_URL=postgresql://taskflow_user:${random_password.db_password.result}@postgres:5432/taskflow",
    "REDIS_URL=redis://redis:6379",
    "JWT_SECRET=${random_password.jwt_secret.result}"
  ]

  networks_advanced {
    name    = docker_network.taskflow.name
    aliases = ["backend"]
  }

  depends_on = [
    docker_container.postgres,
    docker_container.redis
  ]

  labels {
    label = "managed-by"
    value = "terraform"
  }
}

resource "docker_container" "frontend" {
  name    = "terraform-taskflow-frontend"
  image   = docker_image.frontend.image_id
  restart = "unless-stopped"

  ports {
    internal = 80
    external = var.frontend_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.taskflow.name
  }

  depends_on = [
    docker_container.backend
  ]

  labels {
    label = "managed-by"
    value = "terraform"
  }

  labels {
    label = "environment"
    value = var.environment
  }
}

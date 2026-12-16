# Lab 2 - Container Registry and Local VM Deployment

## Objective

Publish versioned Docker images to a local container registry
and deploy the TaskFlow application on a separate Linux VM.

## Local Container Registry

Registry: localhost:5000

Frontend image:
localhost:5000/ssed-frontend:1.0.0

Backend image:
localhost:5000/ssed-backend:1.0.0

## Registry Setup

docker run -d -p 5000:5000 --name local-registry --restart unless-stopped registry:2

## Image Tagging and Publishing

docker tag ssed-ese-mock-frontend localhost:5000/ssed-frontend:1.0.0
docker tag ssed-ese-mock-backend localhost:5000/ssed-backend:1.0.0

docker push localhost:5000/ssed-frontend:1.0.0
docker push localhost:5000/ssed-backend:1.0.0

## Virtual Machine

- Platform: Multipass
- VM Name: ssed-vm
- Operating System: Ubuntu 22.04
- CPUs: 2
- RAM: 2 GB
- Disk: 15 GB
- VM IP: 10.97.0.227
- Registry Host: 10.97.0.1:5000

## VM Creation

multipass launch 22.04 --name ssed-vm --cpus 2 --memory 2G --disk 15G

## Firewall Configuration

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw enable

## Deployment Architecture

Four Docker containers run inside the VM:

- Frontend: Nginx, published port 80
- Backend: Node.js, internal port 3000
- PostgreSQL: internal port 5432
- Redis: internal port 6379

All containers communicate through the app-net bridge network.
PostgreSQL uses a persistent Docker volume.

Database credentials and JWT secrets are stored locally
and are excluded from the repository.

## Networking Challenge and Resolution

Direct connectivity from WSL Ubuntu to the Multipass VM
timed out for both HTTP and SSH.

Mirrored networking was enabled but did not resolve
direct VM connectivity.

Windows port forwarding enabled diagnostic HTTP and SSH access.

Final automated verification was executed using Git Bash,
which could directly access the actual Multipass VM IP.

The original verification logic was not modified.

## Health Check

Endpoint: http://10.97.0.227/health

Response:
{"status":"ok","postgres":"ok","redis":"ok"}

## Automated Verification

Command:

bash verify.sh -c verify.env --suite lab2

| Test Case | Description | Score |
|-----------|-------------|-------|
| TC2.1 | Semantic versioning | 2/2 |
| TC2.2 | Registry manifests | 3/3 |
| TC2.3 | VM HTTP endpoint | 3/3 |
| TC2.4 | Firewall restricted ports | 2/2 |
| TC2.5 | SSH runtime audit | 2/2 |

Final Score: 12/12 (100%)

Passed: 5
Failed: 0
Skipped: 0

Status: Successfully Completed
EOFmkdir -p docs

cat > docs/LAB2.md <<'EOF'
# Lab 2 - Container Registry and Local VM Deployment

## Objective

Publish versioned Docker images to a local container registry
and deploy the TaskFlow application on a separate Linux VM.

## Local Container Registry

Registry: localhost:5000

Frontend image:
localhost:5000/ssed-frontend:1.0.0

Backend image:
localhost:5000/ssed-backend:1.0.0

## Registry Setup

docker run -d -p 5000:5000 --name local-registry --restart unless-stopped registry:2

## Image Tagging and Publishing

docker tag ssed-ese-mock-frontend localhost:5000/ssed-frontend:1.0.0
docker tag ssed-ese-mock-backend localhost:5000/ssed-backend:1.0.0

docker push localhost:5000/ssed-frontend:1.0.0
docker push localhost:5000/ssed-backend:1.0.0

## Virtual Machine

- Platform: Multipass
- VM Name: ssed-vm
- Operating System: Ubuntu 22.04
- CPUs: 2
- RAM: 2 GB
- Disk: 15 GB
- VM IP: 10.97.0.227
- Registry Host: 10.97.0.1:5000

## VM Creation

multipass launch 22.04 --name ssed-vm --cpus 2 --memory 2G --disk 15G

## Firewall Configuration

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw enable

## Deployment Architecture

Four Docker containers run inside the VM:

- Frontend: Nginx, published port 80
- Backend: Node.js, internal port 3000
- PostgreSQL: internal port 5432
- Redis: internal port 6379

All containers communicate through the app-net bridge network.
PostgreSQL uses a persistent Docker volume.

Database credentials and JWT secrets are stored locally
and are excluded from the repository.

## Networking Challenge and Resolution

Direct connectivity from WSL Ubuntu to the Multipass VM
timed out for both HTTP and SSH.

Mirrored networking was enabled but did not resolve
direct VM connectivity.

Windows port forwarding enabled diagnostic HTTP and SSH access.

Final automated verification was executed using Git Bash,
which could directly access the actual Multipass VM IP.

The original verification logic was not modified.

## Health Check

Endpoint: http://10.97.0.227/health

Response:
{"status":"ok","postgres":"ok","redis":"ok"}

## Automated Verification

Command:

bash verify.sh -c verify.env --suite lab2

| Test Case | Description | Score |
|-----------|-------------|-------|
| TC2.1 | Semantic versioning | 2/2 |
| TC2.2 | Registry manifests | 3/3 |
| TC2.3 | VM HTTP endpoint | 3/3 |
| TC2.4 | Firewall restricted ports | 2/2 |
| TC2.5 | SSH runtime audit | 2/2 |

Final Score: 12/12 (100%)

Passed: 5
Failed: 0
Skipped: 0

Status: Successfully Completed
EOFmkdir -p docs

cat > docs/LAB2.md <<'EOF'
# Lab 2 - Container Registry and Local VM Deployment

## Objective

Publish versioned Docker images to a local container registry
and deploy the TaskFlow application on a separate Linux VM.

## Local Container Registry

Registry: localhost:5000

Frontend image:
localhost:5000/ssed-frontend:1.0.0

Backend image:
localhost:5000/ssed-backend:1.0.0

## Registry Setup

docker run -d -p 5000:5000 --name local-registry --restart unless-stopped registry:2

## Image Tagging and Publishing

docker tag ssed-ese-mock-frontend localhost:5000/ssed-frontend:1.0.0
docker tag ssed-ese-mock-backend localhost:5000/ssed-backend:1.0.0

docker push localhost:5000/ssed-frontend:1.0.0
docker push localhost:5000/ssed-backend:1.0.0

## Virtual Machine

- Platform: Multipass
- VM Name: ssed-vm
- Operating System: Ubuntu 22.04
- CPUs: 2
- RAM: 2 GB
- Disk: 15 GB
- VM IP: 10.97.0.227
- Registry Host: 10.97.0.1:5000

## VM Creation

multipass launch 22.04 --name ssed-vm --cpus 2 --memory 2G --disk 15G

## Firewall Configuration

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw enable

## Deployment Architecture

Four Docker containers run inside the VM:

- Frontend: Nginx, published port 80
- Backend: Node.js, internal port 3000
- PostgreSQL: internal port 5432
- Redis: internal port 6379

All containers communicate through the app-net bridge network.
PostgreSQL uses a persistent Docker volume.

Database credentials and JWT secrets are stored locally
and are excluded from the repository.

## Networking Challenge and Resolution

Direct connectivity from WSL Ubuntu to the Multipass VM
timed out for both HTTP and SSH.

Mirrored networking was enabled but did not resolve
direct VM connectivity.

Windows port forwarding enabled diagnostic HTTP and SSH access.

Final automated verification was executed using Git Bash,
which could directly access the actual Multipass VM IP.

The original verification logic was not modified.

## Health Check

Endpoint: http://10.97.0.227/health

Response:
{"status":"ok","postgres":"ok","redis":"ok"}

## Automated Verification

Command:

bash verify.sh -c verify.env --suite lab2

| Test Case | Description | Score |
|-----------|-------------|-------|
| TC2.1 | Semantic versioning | 2/2 |
| TC2.2 | Registry manifests | 3/3 |
| TC2.3 | VM HTTP endpoint | 3/3 |
| TC2.4 | Firewall restricted ports | 2/2 |
| TC2.5 | SSH runtime audit | 2/2 |

Final Score: 12/12 (100%)

Passed: 5
Failed: 0
Skipped: 0

Status: Successfully Completed

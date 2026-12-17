# Lab 4 - Kubernetes Deployment, Service and Self-Healing

## Objective

Deploy the TaskFlow application on a local Kubernetes cluster using
declarative manifests, Services and automatic Pod recovery.

## Environment

- Cluster: Minikube
- Driver: Docker
- Kubernetes Version: v1.37.0
- Namespace: default
- CPU Allocation: 2 CPUs
- Memory Allocation: 3072 MB

## Application Architecture

Browser
  -> Frontend NodePort Service
  -> Three Frontend Pods
  -> Backend ClusterIP Service
  -> Backend Pod
  -> PostgreSQL and Redis Services

## Kubernetes Resources

| Resource | Configuration |
|---|---|
| Frontend Deployment | 3 replicas |
| Backend Deployment | 1 replica |
| PostgreSQL Deployment | 1 replica |
| Redis Deployment | 1 replica |
| Frontend Service | NodePort 30080 |
| Backend Service | ClusterIP 3000 |
| PostgreSQL Service | ClusterIP 5432 |
| Redis Service | ClusterIP 6379 |
| PostgreSQL PVC | 1 GiB |
| ConfigMap | Application configuration |
| Secret | Database credentials and JWT secret |

## Manifest Files

- k8s/configmap.yaml
- k8s/db-init.yaml
- k8s/postgres.yaml
- k8s/redis.yaml
- k8s/backend.yaml
- k8s/frontend.yaml
- k8s/nginx-configmap.yaml
- k8s/nginx-k8s.conf
- k8s/secret.yaml (local only, excluded from Git)

## Cluster Setup

    minikube start --driver=docker --cpus=2 --memory=3072

## Load Application Images

    minikube image load localhost:5000/ssed-backend:1.0.0
    minikube image load localhost:5000/ssed-frontend:1.0.0
    minikube image load postgres:16-alpine
    minikube image load redis:7-alpine

## Secret Creation

Generate the local Secret before deploying to a fresh cluster.
Execute the following commands in PowerShell from the repository root.

    $dbPassword = [Guid]::NewGuid().ToString("N")
    $jwtSecret = [Guid]::NewGuid().ToString("N") + [Guid]::NewGuid().ToString("N")
    $databaseUrl = "postgresql://taskflow_user:${dbPassword}@postgres:5432/taskflow"

    kubectl create secret generic taskflow-secret `
      --from-literal="POSTGRES_PASSWORD=$dbPassword" `
      --from-literal="DATABASE_URL=$databaseUrl" `
      --from-literal="JWT_SECRET=$jwtSecret" `
      --dry-run=client -o yaml |
      Set-Content -Path .\k8s\secret.yaml -Encoding ascii

Do not regenerate credentials for an existing initialized database
without coordinating password rotation.

## Deployment

    kubectl apply --dry-run=server -f ./k8s
    kubectl apply -f ./k8s
    kubectl get deployments
    kubectl get pods
    kubectl get services
    kubectl get pvc

All six application Pods reached Running and Ready state.

## Database Verification

PostgreSQL accepted connections successfully.

The following tables were created:

- users
- tasks

Redis connectivity returned PONG.

The PostgreSQL PersistentVolumeClaim was successfully bound.

## Application Access

    kubectl port-forward svc/ssed-frontend-svc 8092:80

Application URL:

    http://127.0.0.1:8092

Health endpoint:

    http://127.0.0.1:8092/health

Verified response:

    {"status":"ok","postgres":"ok","redis":"ok"}

## Nginx Reverse Proxy

A Kubernetes-specific Nginx configuration was created using
ssed-backend-svc:3000 as the backend upstream.

The configuration is mounted using a ConfigMap.

The original Docker Compose Nginx configuration remains unchanged.

## Self-Healing Verification

Original frontend Pod:

    ssed-frontend-c9b78844f-6qgpm

The Pod was manually deleted.

Kubernetes automatically created the replacement Pod:

    ssed-frontend-c9b78844f-snl9x

Original Pod IP: 10.244.0.9
Replacement Pod IP: 10.244.0.10

After recovery:

- Desired replicas: 3
- Ready replicas: 3
- Available replicas: 3
- Service endpoints: 3
- Old Pod: NotFound
- Application health: Successful

## Resource Consumption

Observed Minikube memory usage:

    1.106 GiB / 3 GiB (36.88%)

## Troubleshooting

The backend health check using localhost returned connection refused.

Using the IPv4 loopback address 127.0.0.1 resolved the issue.

Both direct backend and ClusterIP Service health checks succeeded.

The Kubernetes Endpoints API generated a deprecation warning,
but the endpoint verification completed successfully.

## Security

- Backend, PostgreSQL and Redis use internal ClusterIP Services.
- Database credentials and JWT secret are stored in a Kubernetes Secret.
- The local secret.yaml file is excluded from Git.
- Kubernetes Secret base64 encoding is not encryption.
- Only the frontend uses a NodePort Service.

## Official Verification

    bash verify.sh -c verify.env --suite lab4 --allow-destructive

Verification Run: ssed-verify-20261217-163219

| Test Case | Marks | Result |
|---|---|---|
| TC4.1 | 2/2 | PASS |
| TC4.2 | 2/2 | PASS |
| TC4.3 | 3/3 | PASS |
| TC4.4 | 3/3 | PASS |
| TC4.5 | 3/3 | PASS |
| TC4.6 | 4/4 | PASS |
| TC4.7 | 3/3 | PASS |

Passed: 7
Failed: 0
Skipped: 0

Final Score: 20/20 (100%)

## Written Question

### apiVersion

Specifies the Kubernetes API group and version used by a resource.

Examples: apps/v1 for Deployment and v1 for Service.

### kind

Specifies the type of Kubernetes resource being created,
such as Deployment, Service or ConfigMap.

### metadata

Contains identifying information such as the resource name,
namespace, labels and annotations.

### spec

Defines the desired configuration and behavior of the resource.

### replicas

Specifies the desired number of Pod replicas maintained by
a Deployment through its ReplicaSet.

### selector

Identifies Pods using labels.

A Deployment selector identifies its managed Pods, while a Service
selector identifies the Pods that receive its traffic.

### template

Defines the Pod specification used by a Deployment to create Pods,
including labels, containers, images, ports and environment variables.

### Service type

Determines how a Service is exposed.

ClusterIP provides internal cluster access.

NodePort exposes the Service through a port on each cluster node.

LoadBalancer requests an external load balancer where supported.

### port

Specifies the port on which the Kubernetes Service receives traffic.

### targetPort

Specifies the destination port on the selected Pods to which
the Service forwards traffic.

## Conclusion

TaskFlow was successfully deployed on Kubernetes with three
frontend replicas, internal Services, persistent database storage,
health checks and automatic Pod recovery.

All official Lab 4 verification tests passed.

# Lab 5 - Helm Chart Templating and Release Lifecycle

## Objective

Package the TaskFlow application into a reusable Helm chart and
demonstrate installation, upgrade, rollback and uninstallation.

## Environment

- Helm 4.3.3
- Minikube
- Kubernetes
- Docker Desktop
- Local Docker Registry: localhost:5000
- Manual testing namespace: ssed-helm
- Release name: ssed-release
- Chart directory: helm/ssed-makeup

## Chart Structure

helm/ssed-makeup/
    Chart.yaml
    values.yaml
    .helmignore
    files/
        init.sql
    templates/
        _helpers.tpl
        configmap.yaml
        secret.yaml
        db-init.yaml
        postgres.yaml
        redis.yaml
        backend.yaml
        frontend.yaml
        nginx-configmap.yaml

## Dynamic Parameterization

The Helm chart uses Go templates and values.yaml.

Configurable parameters include:

- image.repository
- image.tag
- replicaCount
- service.port
- service.targetPort
- service.type
- Container resource requests and limits
- PostgreSQL storage configuration

The chart does not hardcode a namespace.

## Application Architecture

Frontend Service
    -> Three Nginx frontend replicas
    -> Backend ClusterIP Service
    -> Express backend
    -> PostgreSQL and Redis

PostgreSQL uses a PersistentVolumeClaim.
Database initialization uses the original init.sql file.
Nginx configuration is supplied through a ConfigMap.

Credentials are generated dynamically using Helm templates.
Existing credentials are preserved during upgrades using lookup.

## Chart Validation

    helm lint --strict ./helm/ssed-makeup

Result: 1 chart linted, 0 charts failed.

Dynamic override verification:

    helm template ssed-test ./helm/ssed-makeup --set image.tag=verify-tag-999 --set replicaCount=7 --set service.port=18443

All three overridden values were rendered successfully.

## Application Versions

Version 1.0.0:
- Original TaskFlow application.
- Original blue theme.

Version 2.0.0:
- Updated login page heading.
- Updated dashboard branding.
- Updated browser title.
- Updated frontend package version.
- Green theme.
- Existing application functionality preserved.

## Build and Push Version 2

    docker build -t localhost:5000/ssed-frontend:2.0.0 ./frontend
    docker push localhost:5000/ssed-frontend:2.0.0

Registry verification:

    curl.exe http://localhost:5000/v2/ssed-frontend/tags/list

Both 1.0.0 and 2.0.0 were available.

Load image into Minikube:

    minikube image load localhost:5000/ssed-frontend:2.0.0

## Release Installation

    kubectl create namespace ssed-helm

    helm install ssed-release ./helm/ssed-makeup -n ssed-helm --set image.tag=1.0.0 --wait --timeout 60s

Result:
- Revision 1 deployed.
- Three frontend replicas ready.
- Backend, PostgreSQL and Redis ready.

## Application Upgrade

    helm upgrade ssed-release ./helm/ssed-makeup -n ssed-helm --set image.tag=2.0.0 --wait --timeout 60s

Result:
- Revision 2 deployed.
- Revision 1 superseded.
- Frontend image updated to 2.0.0.

## Defect Simulation and Rollback

A hypothetical UI compatibility issue was used as the
reason for restoring the previous stable release.

No actual application failure was intentionally introduced.

    helm rollback ssed-release 1 -n ssed-helm --wait --timeout 60s

Result:
- Rollback successful.
- Revision 3 deployed.
- Frontend image restored to 1.0.0.
- All six application pods running.
- Zero pod restarts.

## Release History

| Revision | Application Image | Status | Description |
|----------|-------------------|--------|-------------|
| 1 | 1.0.0 | Superseded | Install complete |
| 2 | 2.0.0 | Superseded | Upgrade complete |
| 3 | 1.0.0 | Deployed | Rollback to 1 |

The Chart.yaml appVersion remained 1.0.0.
Actual application versions were verified using container image tags.

## Health Verification

    kubectl exec -n ssed-helm deployment/ssed-frontend -- wget -qO- http://127.0.0.1/health

Observed response:

    {"status":"ok","postgres":"ok","redis":"ok"}

## Troubleshooting

Port-forward connections were interrupted when frontend
pods were replaced during upgrade and rollback.

Port 8093 also remained occupied by an existing listener.

The port-forward was restarted using port 8094:

    kubectl port-forward -n ssed-helm svc/ssed-frontend-svc 8094:80

The application remained healthy inside Kubernetes.

## Resource Utilization

During simultaneous Lab 4 and Lab 5 deployments:

- Minikube memory limit: 3 GiB
- Observed memory usage: 1.38 GiB
- Memory utilization: 46.01 percent

Lab 4 and Lab 5 used separate namespaces.

## Release Uninstallation

    helm uninstall ssed-release -n ssed-helm --wait --timeout 60s

The temporary Helm release resources were removed.

The official verifier independently confirmed that
no Deployment or Service orphans remained.

## Official Verification

    bash verify.sh -c verify.env --suite lab5 --allow-destructive

Run ID: ssed-verify-20261217-170046

| Test Case | Description | Score |
|-----------|-------------|-------|
| TC5.1 | Chart structure and strict lint | 2/2 |
| TC5.2 | Dynamic parameterization | 4/4 |
| TC5.3 | Install Revision 1 | 3/3 |
| TC5.4 | Atomic upgrade Revision 2 | 3/3 |
| TC5.5 | Rollback Revision 3 | 3/3 |
| TC5.6 | Uninstall and cleanup | 3/3 |
| Total | All tests passed | 18/18 |

Passed: 6
Failed: 0
Skipped: 0
Score: 100 percent

## Written Questions

### What is Helm?

Helm is a package manager for Kubernetes that simplifies
deployment and lifecycle management of Kubernetes applications.

### What is a Helm Chart?

A Helm chart is a collection of templates, configuration
values and metadata used to deploy an application.

### What is a Helm Release?

A Helm release is an installed instance of a Helm chart
within a Kubernetes namespace.

### What does helm install do?

It creates a new release and deploys the Kubernetes resources
defined by the chart. The initial revision is Revision 1.

### What does helm upgrade do?

It updates an existing release using modified chart templates
or configuration values and creates a new revision.

### What does helm rollback do?

It restores the configuration of a previous revision while
creating a new revision in the release history.

### Why does rollback create Revision 3 instead of Revision 1?

Helm maintains monotonically increasing revision numbers.
Rollback is recorded as a new release operation.

### What does helm uninstall do?

It removes a Helm release and its associated managed resources.

### What is an atomic upgrade?

An atomic upgrade automatically rolls back changes when
an upgrade fails, helping preserve a working release.

### What is values.yaml?

It stores default configuration values that can be overridden
using custom values files or the --set command-line option.

## Conclusion

The complete Helm release lifecycle was implemented and
verified successfully with a score of 18 out of 18.

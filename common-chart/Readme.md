# common-chart

This Helm chart provides a set of reusable Kubernetes resources for deploying common application configurations, including **Deployment**, **Service**, **Ingress**, **ServiceAccount**, **ServiceEntry**, and **CronJob**.

## How to Use

### 1. Deploy the chart

```bash
helm template --output-dir ./<output_dir> ./charts/common-chart -f <yaml config>
helm template --output-dir ./output ./charts/common-chart -f ./samples/dev-sample-web.yaml
```

### 2. Customize the values.yaml
Each service can be customized by modifying the values.yaml file. Example configurations are included for dev-sample-web and dev-litmus-web in their respective directories.

### 3. Input Variables
The following variables can be customized in the values.yaml file:

- name: Name of the application. This will be used for naming all resources and is also set as the APP_NAME environment variable in the deployment.
- type: Type of workload to deploy. Options: "deployment" (default) or "cron".
- port: Port for the application. This will be set as the APP_PORT environment variable in the deployment.
- image: Docker image for the application.
- schedule: Cron schedule expression (only used when type="cron"). Default: "0 2 * * *"
- command: Command to run in the container (only used when type="cron"). If provided, uses busybox:alpine image with the specified command.
- path: Path for Ingress routing and also set as BASE_PATH environment variable in the deployment.
For example, if path: "/sample-web", the environment variable BASE_PATH will be set to /sample-web.
- host: Host for the Ingress rule.
- role_arn: The IAM role ARN associated with the service account. This should be provided explicitly in values.yaml (e.g., arn:aws:iam::123456789012:role/myapp).
- ingrs_cls: Ingress class name, such as kong-alb-default.
- resources.requests.cpu: CPU request for the container.
- resources.requests.memory: Memory request for the container.
- resources.limits.cpu: CPU limit for the container.
- resources.limits.memory: Memory limit for the container.
- allowed_dests: List of allowed destinations for the ServiceEntry resource. If this is empty, no ServiceEntry will be created.
- envs: Environment variables for the container, specified as key-value pairs.
Example: REGION: "ap-southeast-1"
    - APP_NAME: Automatically set from name input. Used as an environment variable in the container.
    - APP_PORT: Automatically set from port input. Used as an environment variable in the container.
    - BASE_PATH: Automatically set from the path input. Used as an environment variable in the container.
- liveness_path: Optional path for the liveness probe. If empty, the livenessProbe will not be created.
- readiness_path: Optional path for the readiness probe. If empty, the readinessProbe will not be created.

### 4. Example Configurations

#### Example 1: dev-sample-web

```yaml
name: "dev-sample-web"
port: 8080
path: "/sample-web"
image: "183295447653.dkr.ecr.ap-southeast-1.amazonaws.com/aiguardian/sample-web:v0.0.3"
host: "sentinelalb.dev.aiguardian.gov.sg"
role_arn: "arn:aws:iam::183295447653:role/dsaid-aig-dev-sample-web"
ingrs_cls: "kong-alb-default"
resources:
  requests:
    cpu: "100m"
    memory: "200Mi"
  limits:
    cpu: "200m"
    memory: "400Mi"
```

#### Example 2: dev-litmus-web

```yaml
name: "dev-litmus-web"
port: 8080
path: "/litmus-web"
image: "183295447653.dkr.ecr.ap-southeast-1.amazonaws.com/litmus/litmus-web:v0.0.3"
host: "litmusalb.dev.aiguardian.gov.sg"
role_arn: "arn:aws:iam::183295447653:role/dsaid-aig-dev-litmus-web"
ingrs_cls: "kong-alb-default"
resources:
  requests:
    cpu: "100m"
    memory: "200Mi"
  limits:
    cpu: "200m"
    memory: "400Mi"
allowed_dests:
  - "www.example.com"
  - "www.microsoft.com"
  - "litmus.dev.aiguardian.gov.sg"
envs:
  REGION: "ap-southeast-1"
  ENV: "dev"
  LOG_LEVEL: "error"
  SOME_ENV: "some_value"
  SOME_SCRT: "/dsaid/aig/dev/sample-web/uam"
liveness_path: "/healthz"
readiness_path: "/readiness"
```

### 5. Optional Resources

#### ServiceEntry

To omit the ServiceEntry resource, simply leave the allowed_dests field empty in values.yaml:

```yaml
allowed_dests: []
```

If allowed_dests contains values, the ServiceEntry resource will be created, allowing traffic to the specified external hosts.

### 6. CronJob Configuration

#### Example 3: CronJob with Custom Image

```yaml
name: "data-backup-job"
type: "cron"
schedule: "0 2 * * *"  # Daily at 2 AM
image: "my-backup-image:latest"
resources:
  requests:
    cpu: "100m"
    memory: "200Mi"
  limits:
    cpu: "500m"
    memory: "1Gi"
envs:
  BACKUP_LOCATION: "/data/backup"
  AWS_REGION: "ap-southeast-1"
```

#### Example 4: CronJob with Command (uses busybox)

```yaml
name: "cleanup-job"
type: "cron"
schedule: "0 0 * * 0"  # Weekly on Sunday at midnight
command: "find /tmp -type f -mtime +7 -delete && echo 'Cleanup completed'"
resources:
  requests:
    cpu: "50m"
    memory: "64Mi"
  limits:
    cpu: "100m"
    memory: "128Mi"
```

**Note**: When `type: "cron"` is used:
- Only `cron.yaml` and `serviceaccount.yaml` are included in the kustomization
- `deployment.yaml`, `service.yaml`, and `pdb.yaml` are excluded
- If `command` is provided, it uses `busybox:alpine` image
- If `image` is provided without `command`, it uses the specified image
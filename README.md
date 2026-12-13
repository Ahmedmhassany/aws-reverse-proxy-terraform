# AWS Reverse Proxy Infrastructure with Terraform and Jenkins

A two-tier web setup on AWS, defined in Terraform and deployed through a Jenkins pipeline. Public traffic reaches an Nginx reverse proxy, which forwards it through an internal load balancer to application servers that have no public IP.

## Architecture

```mermaid
flowchart LR
    user([Internet user]) -->|HTTP :80| palb

    subgraph vpc["VPC 10.0.0.0/16 (eu-north-1)"]
        subgraph public["Public subnets (eu-north-1a, eu-north-1b)"]
            palb[Public ALB]
            nginx[Nginx reverse proxy<br/>Auto Scaling group]
        end
        subgraph private["Private subnets (eu-north-1a, eu-north-1b)"]
            ialb[Internal ALB]
            app[Apache app servers<br/>Auto Scaling group]
            eice[EC2 Instance<br/>Connect Endpoint]
        end
        s3ep[S3 gateway endpoint]
    end

    palb --> nginx
    nginx -->|proxy_pass| ialb
    ialb --> app
    app -.->|HTTPS| s3ep
    admin([Admin]) -.->|SSH| eice
    eice -.-> nginx
    eice -.-> app
```

**Request path:** user → public ALB → Nginx proxy → internal ALB → app server.

| Layer | Resources |
|---|---|
| Network | VPC with 2 public and 2 private subnets across 2 Availability Zones, internet gateway, one public route table, one route table per private subnet, S3 gateway endpoint |
| Entry | Public Application Load Balancer, HTTP listener on port 80 |
| Proxy tier | Launch template and Auto Scaling group for Nginx in the public subnets, registered with the public ALB's target group |
| App tier | Internal Application Load Balancer, launch template and Auto Scaling group for Apache in the private subnets |
| Access | EC2 Instance Connect Endpoint in a private subnet, so SSH needs no bastion host and no public IP on the app servers |

## Security design

- **Each tier accepts traffic only from the tier in front of it.** The security groups reference each other instead of IP ranges: public ALB → Nginx → internal ALB → app servers, all on port 80.
- **App servers are private.** They have no public IP and no route to the internet. They reach S3 through the gateway endpoint, so no NAT gateway is needed.
- **SSH is restricted.** It comes through the EC2 Instance Connect Endpoint, or to the Nginx tier from one admin IP range passed in as the variable `admin_ssh_cidr`, never stored in the repo.
- **IMDSv2 is required** on both launch templates (`http_tokens = "required"`).
- **Health checks:** both target groups check `/` over HTTP and expect a `200` response.

## CI/CD pipeline

```mermaid
flowchart LR
    gh[GitHub repo] --> jenkins[Jenkins]
    jenkins --> init[terraform init] --> validate[terraform validate] --> plan[terraform plan]
    plan -->|no changes| done([Stop])
    plan -->|changes found| approve{Manual approval}
    approve -->|approved| apply[terraform apply<br/>saved plan]
```

The [`Jenkinsfile`](Jenkinsfile):

1. Prints the Terraform and AWS CLI versions, then checks the AWS identity with `aws sts get-caller-identity`.
2. Runs `terraform init` and `terraform validate`.
3. Runs `terraform plan -detailed-exitcode` and saves the plan to a file. Exit code `0` means no changes, `2` means changes, and `1` fails the build.
4. **Waits for a person to approve, only when the plan has changes.** A run with no changes ends without asking.
5. Applies **the saved plan**, so what gets applied is exactly what was reviewed.

Builds never run in parallel (`disableConcurrentBuilds`), and the plan file is deleted after every run. AWS keys, the state bucket name and the admin IP range come from the Jenkins credential store.

## Terraform state

State lives in an S3 backend with encryption and S3-native state locking (`use_lockfile`, Terraform 1.10+). The network (VPC, subnets, gateway, route tables, S3 endpoint) and the security groups were first built in the AWS console, then brought under Terraform with [`import`](import.tf) blocks, so Terraform manages them without recreating them.

## Repository layout

| File | Contents |
|---|---|
| `provider.tf` | Terraform and AWS provider versions, region |
| `backend.tf` | S3 backend (the bucket name is passed at init time) |
| `variables.tf` | Input variables |
| `network.tf` | VPC, subnets, internet gateway, route tables, S3 endpoint, security groups |
| `security-group-rules.tf` | Ingress and egress rules |
| `load-balancers.tf`, `listeners.tf`, `target-groups.tf` | Public and internal ALBs |
| `launch-templates.tf`, `auto-scaling-groups.tf` | Nginx and app server tiers |
| `nginx-user-data.sh.tftpl` | Installs Nginx and configures the reverse proxy. The internal ALB's DNS name is filled in by Terraform. |
| `app-server-user-data.sh` | Installs Apache and serves a test page |
| `eice.tf` | EC2 Instance Connect Endpoint |
| `import.tf` | Import blocks for the resources first created in the console |
| `Jenkinsfile` | The CI/CD pipeline |

## Running it

Requirements: Terraform 1.10 or newer, AWS credentials, and an S3 bucket for state.

```bash
cp backend.hcl.example backend.hcl            # set your state bucket
cp terraform.tfvars.example terraform.tfvars  # set your IP range for SSH
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

`backend.hcl` and `terraform.tfvars` are in `.gitignore`.

### Jenkins setup

The pipeline expects three credentials in Jenkins:

| Credential ID | Type | Value |
|---|---|---|
| `aws-terraform-credentials` | Username with password | AWS access key ID / secret access key |
| `tf-state-bucket` | Secret text | Name of the S3 state bucket |
| `admin-ssh-cidr` | Secret text | Admin IP range for SSH, for example `203.0.113.10/32` |

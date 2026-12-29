# Node.js Automated Deployment on AWS EC2 (Terraform + Docker + GitHub Actions)

End-to-end DevOps pipeline demonstrating Infrastructure as Code (IaC) provisioning on AWS using modular **Terraform**, containerization with **Docker**, and automated CI/CD deployment to **Amazon EC2** via **GitHub Actions**.

---

## Architecture & Workflow

```text
Developer Push (main)
       │
       ▼
GitHub Actions CI/CD
  ├── 1. Build Docker image (node:22-slim, non-root user)
  ├── 2. Push image to Docker Hub
  └── 3. SSH into AWS EC2 & deploy latest container
```

### Tech Stack
* **Application:** Node.js (`server.js` + `public/` static assets)
* **Containerization:** Docker (`node:22-slim`, non-root runtime user)
* **Infrastructure as Code:** Terraform (Modular VPC, Public Subnet, IGW, Route Table, Security Group, Key Pair, Ubuntu 24.04 EC2)
* **CI/CD:** GitHub Actions + Docker Hub + SSH Deployment

---

## Repository Structure

```text
Nodejs-EC2-Deployment/
├── .github/
│   └── workflows/          # GitHub Actions CI/CD pipeline
├── public/                 # Static frontend assets (HTML, CSS, JS)
├── terraform/              # Modular AWS infrastructure
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── modules/
│       ├── vpc/            # VPC, Public Subnet, IGW, Route Table
│       └── ec2/            # Security Group, SSH Key Pair, Ubuntu EC2 + Docker setup
├── .env.example            # Template for required environment variables
├── .gitignore              # Excludes node_modules, .env, .terraform, tfstate, tfvars
├── Dockerfile              # Production container build configuration
├── package.json            # Node.js dependencies and scripts
├── package-lock.json
└── server.js               # Node.js server entry point
```

---

## Prerequisites

* [AWS CLI](https://amazon.com) configured with valid credentials (`aws configure`)
* [Terraform](https://hashicorp.com) (`>= 1.5.0`)
* [Docker](https://docker.com) & a [Docker Hub](https://docker.com) account
* An SSH key pair generated locally (`~/.ssh/ops-starter` and `~/.ssh/ops-starter.pub`)

---

## Step 1: Provision AWS Infrastructure with Terraform

1. Navigate to the `terraform` directory:
   ```bash
   cd terraform
   ```

2. Create a `terraform.tfvars` file with your settings:
   ```hcl
   aws_region        = "ap-south-1"
   availability_zone = "ap-south-1a"
   my_ip             = "YOUR_PUBLIC_IP"
   instance_type     = "t3.micro"
   key_name          = "ops-starter"
   public_key_path   = "~/.ssh/ops-starter.pub"
   ```

3. Initialize, validate, and apply the configuration:
   ```bash
   terraform init
   terraform validate
   terraform apply -auto-approve
   ```

4. Note the `ec2_public_ip` output printed after deployment.

---

## Step 2: Configure GitHub Secrets

In your GitHub repository, navigate to **Settings → Secrets and variables → Actions** and add the following secrets for the CI/CD workflow:

| Secret Name | Description |
| :--- | :--- |
| `DOCKERHUB_USERNAME` | Your Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub Personal Access Token |
| `EC2_HOST` | Public IPv4 address of the EC2 instance (`ec2_public_ip`) |
| `EC2_USER` | SSH username (`ubuntu`) |
| `EC2_SSH_KEY` | Private SSH key contents (`~/.ssh/ops-starter`) |

---

## Step 3: Run Locally with Docker (Optional)

1. Copy `.env.example` to `.env` and update values if needed:
   ```bash
   cp .env.example .env
   ```

2. Build and run the container locally:
   ```bash
   docker build -t nodejs-ec2-app .
   docker run -d -p 3000:3000 --env-file .env --name nodejs-app nodejs-ec2-app
   ```

3. Access the application at `http://localhost:3000`.

---

## Cleanup

To avoid ongoing AWS charges after testing, destroy all Terraform-managed resources:

```bash
cd terraform
terraform destroy -auto-approve
```

# Mastering Infrastructure as Code with Terraform

A comprehensive learning guide with hands-on exercises to master Infrastructure as Code (IaC) using Terraform.

## Table of Contents

1. [Introduction](#introduction)
2. [Prerequisites](#prerequisites)
3. [Fundamentals](#fundamentals)
4. [Exercises](#exercises)
5. [Best Practices](#best-practices)
6. [Resources](#resources)

---

## Introduction

This workshop covers the essentials of using Terraform to manage cloud infrastructure as code. You'll learn to:
- Write infrastructure declarations using HCL (HashiCorp Configuration Language)
- Manage cloud resources across multiple providers
- Apply best practices for infrastructure management
- Organize code using modules and workspaces

---

## Prerequisites

Before starting, ensure you have:
- Terraform installed (version 1.0+)
- A cloud provider account (AWS, Azure, or GCP)
- Basic knowledge of cloud concepts
- Text editor or IDE (VS Code recommended)
- Git for version control

### Installation

```bash
# Install Terraform
# macOS
brew install terraform

# Linux
sudo apt-get install terraform

# Windows
choco install terraform
```

Verify installation:
```bash
terraform version
```

---

## Fundamentals

### Core Concepts

#### 1. **Providers**
- Define which cloud platform to use
- Manage authentication and configuration
- Example: AWS, Azure, Google Cloud, DigitalOcean

#### 2. **Resources**
- Infrastructure objects managed by Terraform
- Examples: EC2 instances, S3 buckets, databases

#### 3. **Variables**
- Input values for configuration
- Can be defined with defaults or passed at runtime
- Supports various types: string, number, bool, list, map, object

#### 4. **Outputs**
- Return values from infrastructure
- Display important resource information
- Used for referencing across modules

#### 5. **State**
- Tracks current infrastructure state
- Stored locally or remotely
- Critical for Terraform operations

#### 6. **Modules**
- Reusable groups of resources
- Organize code into components
- Enable code sharing across projects

#### 7. **Terraform Plan**
- Dry-run command that shows what changes will be made
- Safe way to preview infrastructure changes before applying them
- Creates an execution plan without modifying actual resources

### Understanding `terraform plan`

When you run `terraform plan`, Terraform performs the following operations:

#### What Happens During `terraform plan`:

1. **Configuration Parsing**
   - Reads and validates all `.tf` files in the working directory
   - Parses HCL syntax and checks for errors
   - Loads variable values from tfvars files and command-line arguments

2. **State Comparison**
   - Reads the current state from the backend (local or remote)
   - Compares desired configuration with actual infrastructure state
   - Identifies what's new, what's being modified, and what needs deletion

3. **Dependency Resolution**
   - Analyzes resource dependencies (explicit and implicit)
   - Determines the correct order for applying changes
   - Validates that all referenced resources exist

4. **Provider Initialization**
   - Initializes provider plugins (AWS, Azure, GCP, etc.)
   - Authenticates with cloud providers
   - Prepares to query existing resources if needed

5. **Change Detection**
   - Identifies resource additions (green `+`)
   - Identifies resource modifications (yellow `~`)
   - Identifies resource deletions (red `-`)
   - Shows specific attribute changes

6. **Plan Output Generation**
   - Creates an execution plan showing all proposed changes
   - Calculates resource count changes
   - Displays the plan on screen and can save to a file

#### Example Output:

```
Terraform will perform the following actions:

  # aws_s3_bucket.my_bucket will be created
  + resource "aws_s3_bucket" "my_bucket" {
      + bucket = "my-unique-bucket-name"
      + id     = (known after apply)
      + tags   = {
          + "Environment" = "dev"
        }
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

#### Plan Symbols:
- `+` (green) - Resource will be created
- `~` (yellow) - Resource will be modified
- `-` (red) - Resource will be destroyed
- `(unknown after apply)` - Value determined after infrastructure is created

#### Key Benefits:

✓ **Safety First** - Preview changes before applying
✓ **Review Gate** - Team can review and approve planned changes
✓ **Cost Estimation** - Identify expensive resources before deployment
✓ **Audit Trail** - Document what changes were planned
✓ **CI/CD Integration** - Automated checks in pipeline

#### Common Usage:

```bash
# Simple plan
terraform plan

# Save plan to file
terraform plan -out=tfplan

# Plan with specific variables
terraform plan -var="instance_count=3"

# Plan for specific resource
terraform plan -target=aws_instance.web

# Detailed output
terraform plan -json > plan.json
```

---

## Exercises

### Exercise 1: Initial Setup & First Resource

**Objective:** Set up Terraform configuration and provision a simple resource.

**Steps:**

1. Create a project directory:
```bash
mkdir terraform-project && cd terraform-project
```

2. Create `main.tf`:
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-unique-bucket-name-${data.aws_caller_identity.current.account_id}"
}

data "aws_caller_identity" "current" {}
```

3. Initialize Terraform:
```bash
terraform init
```
- Terraform checks your configuration folder
- Downloads providers plugin (local, AWS, Azure ...)
- Sets up the backendis basically where Terraform stores the state file, which tracks what infrastructure exists. By default, Terraform stores this locally in a file called terraform.tfstate. But you can configure a remote backend like S3, Azure Blob, GCP Storage, or Terraform Cloud.
- Initializes modules – If you’re using modules from the registry or other sources, Terraform downloads them.
- Prepares the working directory – Essentially, it makes your folder ready for terraform plan and terraform apply.
4. Preview changes:
```bash
terraform plan
```

5. Apply configuration:
```bash
terraform apply
```

6. Verify S3 bucket creation in AWS Console.

**Deliverable:** Screenshot of created S3 bucket.

---

### Exercise 2: Variables & Outputs

**Objective:** Use variables and outputs for flexible configuration.

**Steps:**

1. Create `variables.tf`:
```hcl
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "Bucket name must be between 3 and 63 characters."
  }
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "terraform-workshop"
  }
}
```

2. Create `outputs.tf`:
```hcl
output "bucket_name" {
  description = "Name of the created S3 bucket"
  value       = aws_s3_bucket.my_bucket.id
}

output "bucket_arn" {
  description = "ARN of the created S3 bucket"
  value       = aws_s3_bucket.my_bucket.arn
}

output "bucket_region" {
  description = "Region of the bucket"
  value       = aws_s3_bucket.my_bucket.region
}
```

3. Create `terraform.tfvars`:
```hcl
aws_region = "us-east-1"
bucket_name = "my-workshop-bucket"
tags = {
  Environment = "development"
  Project     = "terraform-workshop"
  Owner       = "devops-team"
}
```

4. Apply with variables:
```bash
terraform apply -var-file="terraform.tfvars"
```

**Deliverable:** Show terraform outputs and tfvars file.

---

### Exercise 3: EC2 Instance & Security Groups

**Objective:** Provision EC2 instance with security group configuration.

**Steps:**

1. Create `ec2.tf`:
```hcl
resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Security group for web servers"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    sudo apt-get update
    sudo apt-get install -y nginx
    sudo systemctl start nginx
  EOF
  )

  tags = merge(var.tags, {
    Name = "web-server"
  })
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
```

2. Update `outputs.tf`:
```hcl
output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.web.public_ip
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.web.id
}
```

3. Deploy:
```bash
terraform plan
terraform apply
```

4. Access the web server:
```bash
curl http://<instance_public_ip>
```

**Deliverable:** EC2 instance running and accessible via public IP.

---

### Exercise 4: Creating Modules

**Objective:** Build reusable infrastructure modules.

**Steps:**

1. Create module directory structure:
```bash
mkdir -p modules/vpc
mkdir -p modules/web_server
```

2. Create `modules/vpc/main.tf`:
```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, { Name = "${var.environment}-vpc" })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = merge(var.tags, { Name = "${var.environment}-public-subnet" })
}

data "aws_availability_zones" "available" {
  state = "available"
}
```

3. Create `modules/vpc/variables.tf`:
```hcl
variable "vpc_cidr" {
  type        = string
  description = "CIDR block for VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for public subnet"
  default     = "10.0.1.0/24"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {}
}
```

4. Create `modules/vpc/outputs.tf`:
```hcl
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}
```

5. Use module in `main.tf`:
```hcl
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr           = "10.0.0.0/16"
  public_subnet_cidr = "10.0.1.0/24"
  environment        = "dev"
  tags               = var.tags
}
```

6. Apply changes:
```bash
terraform init
terraform apply
```

**Deliverable:** VPC and subnet created using custom module.

---

### Exercise 5: State Management & Backend

**Objective:** Configure remote state management.

**Steps:**

1. Create `backend.tf`:
```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket"
    key            = "workshop/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
```

2. Create S3 bucket and DynamoDB table for state:
```bash
# Create manually or use AWS CLI:
aws s3api create-bucket --bucket terraform-state-bucket --region us-east-1
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5
```

3. Initialize with remote backend:
```bash
terraform init
```

4. Verify state is stored remotely:
```bash
terraform state list
terraform state show
```

**Deliverable:** Terraform state stored in S3 with state locking enabled.

---

### Exercise 6: Workspaces

**Objective:** Manage multiple environments using workspaces.

**Steps:**

1. List current workspaces:
```bash
terraform workspace list
```

2. Create new workspaces:
```bash
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod
```

3. Switch workspaces:
```bash
terraform workspace select dev
terraform workspace select prod
```

4. Create environment-specific variables:
```bash
# terraform.dev.tfvars
environment = "dev"
instance_type = "t3.micro"

# terraform.prod.tfvars
environment = "prod"
instance_type = "t3.large"
```

5. Apply to specific workspace:
```bash
terraform workspace select dev
terraform apply -var-file="terraform.dev.tfvars"

terraform workspace select prod
terraform apply -var-file="terraform.prod.tfvars"
```

6. View workspace-specific state:
```bash
terraform state list
terraform workspace show
```

**Deliverable:** Multiple workspaces managing different environment configurations.

---

### Exercise 7: Data Sources & Locals

**Objective:** Use data sources and local values for dynamic configuration.

**Steps:**

1. Create `locals.tf`:
```hcl
locals {
  common_tags = {
    Project     = "terraform-workshop"
    ManagedBy   = "terraform"
    CreatedAt   = timestamp()
  }

  environment_config = {
    dev = {
      instance_type = "t3.micro"
      instance_count = 1
    }
    prod = {
      instance_type = "t3.large"
      instance_count = 3
    }
  }

  current_env = terraform.workspace
}
```

2. Use locals in resources:
```hcl
resource "aws_instance" "app" {
  count         = local.environment_config[local.current_env].instance_count
  ami           = data.aws_ami.ubuntu.id
  instance_type = local.environment_config[local.current_env].instance_type

  tags = merge(local.common_tags, {
    Name = "app-server-${count.index + 1}"
  })
}
```

3. Query data sources:
```hcl
# Get current AWS account info
data "aws_caller_identity" "current" {}

# Get latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
```

4. Apply:
```bash
terraform apply
```

**Deliverable:** Multiple instances created based on environment with consistent tagging.

---

### Exercise 8: Dependencies & Depends_on

**Objective:** Manage explicit and implicit dependencies.

**Steps:**

1. Create `dependencies.tf`:
```hcl
# Implicit dependency (Terraform detects automatically)
resource "aws_security_group" "alb" {
  name = "alb-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Explicit dependency
resource "aws_lb" "main" {
  name               = "my-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public.id]

  depends_on = [aws_internet_gateway.main]

  tags = var.tags
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = var.tags
}
```

2. Visualize dependencies:
```bash
terraform graph | dot -Tsvg > graph.svg
```

3. Apply and verify order:
```bash
terraform apply
```

**Deliverable:** Dependency graph showing resource relationships.

---

### Exercise 9: Conditional Logic & Count

**Objective:** Use conditionals and count for dynamic resources.

**Steps:**

1. Create `conditional.tf`:
```hcl
variable "enable_monitoring" {
  type    = bool
  default = true
}

variable "instance_count" {
  type    = number
  default = 2
}

# Conditional resource creation
resource "aws_cloudwatch_log_group" "app" {
  count             = var.enable_monitoring ? 1 : 0
  name              = "/aws/app/${var.environment}"
  retention_in_days = 7

  tags = var.tags
}

# Count for multiple instances
resource "aws_instance" "server" {
  count           = var.instance_count
  ami             = data.aws_ami.ubuntu.id
  instance_type   = "t3.micro"
  subnet_id       = aws_subnet.public.id

  tags = merge(var.tags, {
    Name = "server-${count.index + 1}"
  })
}

# Output with conditional access
output "log_group_name" {
  value = var.enable_monitoring ? aws_cloudwatch_log_group.app[0].name : "N/A"
}

output "instance_ids" {
  value = [for instance in aws_instance.server : instance.id]
}
```

2. Test with different variable values:
```bash
terraform apply -var="enable_monitoring=true" -var="instance_count=3"
terraform apply -var="enable_monitoring=false" -var="instance_count=1"
```

**Deliverable:** Infrastructure scaled and configured based on variables.

---

### Exercise 10: For_each & Dynamic Blocks

**Objective:** Use for_each and dynamic blocks for advanced iteration.

**Steps:**

1. Create `for_each.tf`:
```hcl
variable "subnets" {
  type = map(object({
    cidr_block = string
    az         = string
  }))
  default = {
    public-1 = {
      cidr_block = "10.0.1.0/24"
      az         = "us-east-1a"
    }
    public-2 = {
      cidr_block = "10.0.2.0/24"
      az         = "us-east-1b"
    }
  }
}

variable "security_group_rules" {
  type = map(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = {
    http = {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
    https = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
    ssh = {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/16"]
    }
  }
}

# For_each with subnets
resource "aws_subnet" "main" {
  for_each          = var.subnets
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.az

  tags = merge(var.tags, { Name = each.key })
}

# Dynamic blocks for security group rules
resource "aws_security_group" "main" {
  name   = "main-sg"
  vpc_id = aws_vpc.main.id

  dynamic "ingress" {
    for_each = var.security_group_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.key
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

# Reference for_each resources
output "subnet_ids" {
  value = { for name, subnet in aws_subnet.main : name => subnet.id }
}
```

2. Apply:
```bash
terraform apply
```

**Deliverable:** Multiple subnets and security rules created dynamically.

---

## Best Practices

### 1. **State Management**
- Always use remote backend for team environments
- Enable state locking to prevent concurrent modifications
- Encrypt state files (especially sensitive data)
- Backup state files regularly
- Never commit tfstate files to version control

### 2. **Code Organization**
```
project/
├── main.tf              # Provider and main resources
├── variables.tf         # Input variables
├── outputs.tf          # Output values
├── locals.tf           # Local values
├── terraform.tfvars    # Variable values (in .gitignore)
├── .gitignore
├── modules/
│   ├── vpc/
│   ├── web_server/
│   └── database/
└── environments/
    ├── dev/
    ├── staging/
    └── prod/
```

### 3. **Naming Conventions**
- Use descriptive resource names
- Follow AWS naming standards
- Use consistent prefixes for environment
- Use hyphens for resource names

### 4. **Security**
- Never hardcode credentials in code
- Use AWS IAM roles and assume roles
- Encrypt sensitive variables
- Use separate AWS accounts for environments
- Enable versioning on state buckets
- Restrict state file access with bucket policies

### 5. **Variables & Validation**
```hcl
variable "instance_count" {
  type = number
  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10
    error_message = "Instance count must be between 1 and 10."
  }
}
```

### 6. **Tagging Strategy**
```hcl
locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
    CostCenter  = var.cost_center
    Owner       = var.owner
  }
}
```

### 7. **Testing & Validation**
```bash
# Validate syntax
terraform validate

# Format code
terraform fmt -recursive

# Check for security issues
tflint

# Plan and review
terraform plan -out=tfplan
terraform show tfplan
```

### 8. **CI/CD Integration**
- Automate `terraform plan` in pull requests
- Require approval for production applies
- Store credentials in secure vaults (GitHub Secrets, Vault)
- Use specific Terraform versions
- Implement cost estimation checks

---

## Resources

### Official Documentation
- [Terraform Official Docs](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices)

### Learning Materials
- [Terraform Learning Path](https://learn.hashicorp.com/terraform)
- [Terraform Associate Certification](https://www.hashicorp.com/certification/terraform-associate)
- [Terraform by HashiCorp on Udemy](https://www.udemy.com/course/terraform-certified/)

### Tools
- [Terraform Cloud](https://app.terraform.io) - Remote state management
- [TFLint](https://github.com/terraform-linters/tflint) - Terraform linter
- [Terratest](https://terratest.gruntwork.io/) - Testing framework
- [Terragrunt](https://terragrunt.gruntwork.io/) - Wrapper for Terraform

### Community
- [HashiCorp Community Forum](https://discuss.hashicorp.com/c/terraform)
- [Stack Overflow - terraform tag](https://stackoverflow.com/questions/tagged/terraform)

---

## Troubleshooting

### Common Issues

**Issue:** `terraform init` fails with provider lock error
```bash
# Solution: Update lock file
terraform init -upgrade
```

**Issue:** State lock timeout
```bash
# Solution: Force unlock (use with caution)
terraform force-unlock <LOCK_ID>
```

**Issue:** Module not found
```bash
# Solution: Reinitialize
terraform init -upgrade
```

**Issue:** Resource already exists
```bash
# Solution: Import existing resource
terraform import aws_instance.web i-1234567890abcdef0
```

---

## Completion Checklist

- [ ] Completed Exercise 1: Initial Setup
- [ ] Completed Exercise 2: Variables & Outputs
- [ ] Completed Exercise 3: EC2 & Security Groups
- [ ] Completed Exercise 4: Modules
- [ ] Completed Exercise 5: State Management
- [ ] Completed Exercise 6: Workspaces
- [ ] Completed Exercise 7: Data Sources & Locals
- [ ] Completed Exercise 8: Dependencies
- [ ] Completed Exercise 9: Conditionals & Count
- [ ] Completed Exercise 10: For_each & Dynamic Blocks

---

**Happy Terraforming! 🚀**


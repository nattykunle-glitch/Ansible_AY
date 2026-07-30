# Cloud Engineer Challenge 3: Infrastructure as Code with Terraform and Ansible

Provisions AWS infrastructure with Terraform (modular, environment-based) and configures it with Ansible, deploying a live "Hello, World!" web page on Nginx.

## Architecture

- Terraform provisions:
  - 1 VPC-default-based Security Group (SSH + HTTP access)
  - 1 IAM Role + Instance Profile (S3 access + CloudWatch Agent permissions)
  - 1 S3 bucket (versioned, encrypted, private)
  - 3 EC2 instances (Ubuntu 22.04): 1 master (runs Nginx) + 2 worker nodes (managed for OS updates)
- Ansible configures:
  - Installs and configures Nginx on the master, deploying a templated "Hello, World!" page
  - Runs package updates across master + both workers via a shared inventory

## Prerequisites

- WSL2 (Ubuntu) if on Windows, or native Linux/macOS
- Terraform >= 1.5.0
- Ansible
- AWS CLI v2, configured (aws configure) with an IAM user that has EC2, IAM, S3, and VPC permissions
- An AWS account (free tier eligible resources used throughout)

## Project Structure

terraform-ansible-webserver/
- terraform/
  - modules/
    - networking/   Security group (SSH + HTTP)
    - iam/          IAM role, policy, instance profile
    - s3/           S3 bucket (versioned, encrypted, private)
    - ec2/          Reusable EC2 instance module
  - environments/dev/  Root config: wires modules together with real values
- ansible/
  - inventory/hosts.ini    Server groups: master, workers, all_servers
  - roles/webserver/       Installs Nginx, deploys index.html
  - playbook.yml           Configures the master web server
  - update-packages.yml    Updates OS packages across all servers
- docs/
  - TROUBLESHOOTING.md

## Setup and Deployment

### 1. Clone the repo
git clone YOUR_REPO_URL
cd terraform-ansible-webserver

### 2. Create an EC2 key pair (if you don't already have one)
aws ec2 create-key-pair --key-name dev-web-key --query 'KeyMaterial' --output text > dev-web-key.pem
chmod 400 dev-web-key.pem

### 3. Configure Terraform variables
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
Edit terraform.tfvars: set key_name and a globally unique bucket_name

### 4. Provision infrastructure
terraform init
terraform plan
terraform apply
Note the instance_public_ip and worker_public_ips in the output.

### 5. Update the Ansible inventory
Edit ansible/inventory/hosts.ini and replace the IPs under [master] and [workers] with the ones from the Terraform output.

### 6. Configure the web server
cd ../../../ansible
ansible -i inventory/hosts.ini webserver -m ping
ansible-playbook -i inventory/hosts.ini playbook.yml

### 7. Verify
Visit http://instance_public_ip in a browser - you should see "Hello, World!"

### 8. Optional: update packages across all servers
ansible-playbook -i inventory/hosts.ini update-packages.yml

## Code Explanation

Terraform modules are self-contained, reusable units (variables.tf = inputs, main.tf = resources, outputs.tf = exposed values). The dev environment calls each module and wires outputs of one into inputs of another, for example the security group ID flows into the EC2 module.

IAM follows least-privilege: the EC2 role only gets S3 access to its own bucket plus the AWS-managed CloudWatchAgentServerPolicy, rather than broad admin permissions.

Ansible role (webserver) separates tasks (what to do), templates (a Jinja2 HTML file that injects the live hostname), and handlers (restart Nginx only if the page content actually changed).

Inventory groups: [master] and [workers] are separate groups; [all_servers:children] combines them so playbooks can target one, the other, or everything.

## Live URL

Web page: http://instance_public_ip (see Terraform output for current IP)

## Troubleshooting

See docs/TROUBLESHOOTING.md for issues encountered during development and their fixes.

## Cleanup

cd terraform/environments/dev
terraform destroy

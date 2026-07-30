# Troubleshooting Log

Real issues encountered while building this project, and how they were resolved.

## 1. Git Bash vs WSL confusion
Initially used Windows cmd and Git Bash instead of WSL. Ansible cannot run on native Windows or Git Bash — it requires a real Linux environment. Fix: opened a dedicated WSL (Ubuntu) terminal in VS Code via the terminal dropdown, and did all subsequent work there.

## 2. Tools installed on Windows are not visible inside WSL
Terraform and AWS CLI were installed on the Windows side first, but WSL is a separate environment with its own installed packages. Fix: reinstalled Terraform (via HashiCorp apt repo), AWS CLI v2 (via official installer script), and Ansible (via apt) inside WSL specifically.

## 3. Working inside a OneDrive-synced Desktop folder
Building the project under a Windows path (C:\Users\...\OneDrive\Desktop\Ansible) caused slow performance and permission issues due to cross-filesystem access and OneDrive's constant syncing. Fix: moved the entire project into the native Linux filesystem at ~/projects/ inside WSL.

## 4. sudo password appears to do nothing when typed
Linux terminals do not show any characters, dots, or cursor movement when typing a sudo password. This looks broken but is expected behavior. Fix: typed the password blind and pressed Enter.

## 5. Running commands from the wrong directory
Several file-creation commands failed with "No such file or directory" because the terminal was inside a subfolder (e.g. ansible/) while the command assumed the project root. Fix: always confirmed the current directory with pwd before running path-relative commands.

## 6. S3 bucket name already exists
S3 bucket names must be globally unique across all AWS accounts, not just within one account. A generic name like "bootstrap" fails. Fix: used a name that includes the AWS account ID, e.g. bootstrap-<account-id>-dev.

## 7. terraform plan fails with "Module not installed"
After adding a new module block to main.tf, terraform plan failed until terraform init was re-run. Terraform only registers new modules during init. Fix: run terraform init any time a new module block is added.

## 8. Large multi-line file pastes get corrupted in the terminal heredoc
Pasting long files (200+ lines) using cat > file << 'EOF' occasionally got interrupted mid-paste, corrupting the file or leaving the heredoc open. Fix: switched to the nano text editor for large files, which handles big pastes reliably. General rule used going forward: short files (under ~30 lines) via heredoc are fine; longer files use nano.

## 9. Default SSH user differs by AMI
Amazon Linux uses ec2-user as the default SSH login; Ubuntu uses ubuntu. Using the wrong username causes SSH/Ansible connection failures. Fix: confirmed ansible_user=ubuntu in the inventory file since Ubuntu 22.04 AMIs were used.


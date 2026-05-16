<#
.SYNOPSIS
  Provision an Ubuntu EC2 instance on AWS using AWS CLI and the provided `user_data.sh`.

.DESCRIPTION
  This script imports a public SSH key, creates a security group allowing SSH and HTTP,
  launches an EC2 instance with the cloud-init `user_data.sh`, waits for it to be running,
  and prints the public IP and SSH command.

.PARAMETER PublicKeyPath
  Path to the public SSH key to import (default: ~/.ssh/decode_task2.pub).

.PARAMETER SshCidr
  CIDR allowed for SSH access (default: 0.0.0.0/0). For security, set to your IP/32.

.PARAMETER Region
  AWS region (default: us-east-1).

Example:
  .\aws_cli_provision.ps1 -PublicKeyPath "$env:USERPROFILE\.ssh\decode_task2.pub" -SshCidr "203.0.113.4/32"
#>

param(
    [string]$PublicKeyPath = "$env:USERPROFILE\.ssh\decode_task2.pub",
    [string]$KeyName = "decode_task2_key",
    [string]$SshCidr = "0.0.0.0/0",
    [string]$Region = "us-east-1",
    [string]$InstanceType = "t3.micro"
)

function Fail($msg){ Write-Error $msg; exit 1 }

if (-not (Get-Command aws -ErrorAction SilentlyContinue)) { Fail "AWS CLI not found. Install and configure credentials first." }
if (-not (Test-Path $PublicKeyPath)) { Fail "Public key not found: $PublicKeyPath" }

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$userDataPath = Join-Path $scriptDir "terraform\user_data.sh"
if (-not (Test-Path $userDataPath)) { Fail "user_data.sh not found at $userDataPath" }

Write-Host "Importing key pair as $KeyName..."
$import = aws ec2 import-key-pair --key-name $KeyName --public-key-material fileb://$PublicKeyPath --region $Region 2>&1
if ($LASTEXITCODE -ne 0) { Write-Host $import; Fail "Failed to import key pair" }

Write-Host "Creating security group..."
$sg_id = aws ec2 create-security-group --group-name decode-task2-sg --description "decode-task2 security group" --query 'GroupId' --output text --region $Region 2>&1
if ($LASTEXITCODE -ne 0) { Write-Host $sg_id; Fail "Failed to create security group" }

aws ec2 authorize-security-group-ingress --group-id $sg_id --protocol tcp --port 22 --cidr $SshCidr --region $Region | Out-Null
aws ec2 authorize-security-group-ingress --group-id $sg_id --protocol tcp --port 80 --cidr 0.0.0.0/0 --region $Region | Out-Null

Write-Host "Finding latest Ubuntu 22.04 AMI (Canonical)..."
$ami = aws ec2 describe-images --owners 099720109477 --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --output text --region $Region
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrEmpty($ami)) { Fail "Failed to find Ubuntu AMI" }

Write-Host "Launching instance..."
$instance_id = aws ec2 run-instances --image-id $ami --instance-type $InstanceType --key-name $KeyName --security-group-ids $sg_id --user-data file://$userDataPath --query 'Instances[0].InstanceId' --output text --region $Region
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrEmpty($instance_id)) { Fail "Failed to launch instance" }

Write-Host "Waiting for instance to be running (this may take ~1-2 minutes)..."
aws ec2 wait instance-running --instance-ids $instance_id --region $Region
if ($LASTEXITCODE -ne 0) { Fail "Instance failed to reach running state" }

$public_ip = aws ec2 describe-instances --instance-ids $instance_id --query 'Reservations[0].Instances[0].PublicIpAddress' --output text --region $Region
Write-Host "Instance launched: $instance_id"
Write-Host "Public IP: $public_ip"
Write-Host "SSH command: ssh -i ~/.ssh/decode_task2 ubuntu@$public_ip"

Write-Host "You can verify the welcome page: http://$public_ip/"

exit 0

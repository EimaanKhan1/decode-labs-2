Task 2 Submission Checklist

What to submit
- `task2_plan.txt` — project plan and steps performed.
- `terraform/` — Terraform configuration used to provision the instance (or exported commands if you used CLI).
- `welcome.html` — the HTML response captured from the server (use `verify_welcome.py` to fetch).
- `instance_details.txt` — include provider, instance-id, public IP, SSH user, key fingerprint.
- `README-submission.md` — short README describing commands you ran and verification steps.

How to provision (summary)
1. Prepare variables in `terraform/terraform.tfvars` (set `public_key_path` and `ssh_cidr`).
2. From `task2/terraform` run:

```bash
terraform init
terraform apply
```

3. Note the outputs `public_ip` and `public_dns` printed by Terraform.

How to verify the welcome page (local)
1. After provisioning, run:

```bash
python verify_welcome.py <PUBLIC_IP>
```

2. The script will save `welcome.html` in the current folder and print HTTP status.

How to collect instance details
1. From AWS Console or AWS CLI, get instance-id and public IP.
2. Save a file `instance_details.txt` containing:
   - Provider: AWS
   - Instance ID: i-0123456789abcdef0
   - Public IP: x.x.x.x
   - SSH user: ubuntu
   - Key fingerprint: (run `ssh-keygen -lf ~/.ssh/decode_task2.pub` locally)

Optional: Create a screenshot of the page or include the `curl` output:

```bash
curl http://<PUBLIC_IP> -o welcome.html
```

Notes
- If you didn't use Terraform, include the exact cloud console steps or CLI commands you used.
- Destroy resources when done: `terraform destroy` from `task2/terraform`.

End of submission checklist.

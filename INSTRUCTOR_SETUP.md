# Lab 14 — instructor setup (offline-capable lab) and answer key

Status: commands written against OpenTofu >= 1.6 and kreuzwerker/docker 3.x.
NOT EXECUTED in the authoring environment. Run the dry run below once on a lab machine.

## 1. Once per lab machine, while internet is available (days before the lab)

1. Install OpenTofu from the official instructions (opentofu.org/docs/intro/install),
   then record `tofu version` in course-variables.md -> TOOL_VERSIONS.
2. Mirror the Docker provider so `tofu init` works with no internet:

       mkdir -p /tmp/tofu-mirror-src && cd /tmp/tofu-mirror-src
       cat > versions.tf <<'TF'
       terraform {
         required_providers {
           docker = {
             source  = "kreuzwerker/docker"
             version = "~> 3.0"
           }
         }
       }
       TF
       sudo tofu providers mirror -platform=linux_amd64 /opt/tofu-mirror
       sudo chmod -R a+rX /opt/tofu-mirror

   Students then use the ~/.tofurc block in Section 2 of the manual.
3. Pre-pull the only image the lab uses:  `docker pull nginx:1.27-alpine`
   (If you choose a newer tag, change the default in variables.tf and the manual.)

## 2. Dry run with the network cable unplugged (30 minutes)

In a temp folder, copy this repo (without .github), set ~/.tofurc, then:

    export TF_VAR_app_token="$(openssl rand -hex 16)"
    tofu init && tofu fmt -check && tofu validate && tofu apply
    for i in 1 2 3 4 5 6; do curl -s "$(tofu output -raw url)"; done
    bash ci.sh deploy-test
    tofu destroy

Confirm these, because slides depend on them:
- [ ] `docker_image` uses the pre-pulled image with no internet.
- [ ] `tofu plan -var lb_port=<port+1>` shows the lb as REPLACE (-/+)   (slides 15, 20)
- [ ] `tofu plan -var replicas=3` shows + web[2] AND -/+ lb               (slide 15)
- [ ] Extra spaces before one "=" make `tofu fmt -check` fail            (manual T7)
- [ ] `tofu workspace select -or-create ci` works in your tofu version    (ci.sh)
- [ ] On GitHub: setup-opentofu accepts `tofu_wrapper: false`; both jobs pass.
Capture any real error text here for future BREAK: items — do not invent it.

## 3. If GitHub is unreachable on the day

Students run `bash ci.sh check` and `bash ci.sh deploy-test` locally (same commands
as the runner) and are signed off on terminal output for C3; they push from home and
submit the Actions screenshots with the deliverables.

## 4. Answer key

T4 blanks: (a) var.replicas  (b) count.index  (c) var.lb_port  (d) docker_container.web[*].name
T7 test-deploy job: see .github/workflows/ci.yml in this repo.
T8 faults (full file, extras/ai_main.tf.txt):
  1 app_token default -> secret in Git history; use TF_VAR_ / GitHub secret
  2 nginx:latest -> unpinned, non-reproducible; pin a tag
  3 web ports published on 0.0.0.0 -> bypass the lb, reachable from the lab network
  4 lb privileged = true -> host-level power; port 80 needs no privilege (Lab 13)
  5 README "commit terraform.tfstate" -> plain-text secrets in Git; use .gitignore + locked remote backend
  Bonus: names have no prefix (clash on shared machines); lb is on no network with
  the web containers and has no nginx config, so it balances nothing - "it deploys" proves little.
Q3: the name and ports changed; containers cannot be changed in place, so tofu replaces.

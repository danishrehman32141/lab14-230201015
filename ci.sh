#!/usr/bin/env bash
# ci.sh - the same checks on your PC and in GitHub Actions.
# Usage:  bash ci.sh check        format, init, validate (changes nothing)
#         bash ci.sh deploy-test  apply in a separate "ci" workspace,
#                                 smoke-test, then always destroy
set -euo pipefail

# Test values: a different prefix and port, so the test never clashes
# with the stack you built by hand on the same machine.
CI_VARS=(-var "prefix=ci" -var "lb_port=18080")

check() {
  tofu fmt -check -recursive
  tofu init -input=false
  tofu validate
}

cleanup() {
  tofu destroy -auto-approve -input=false "${CI_VARS[@]}"
  tofu workspace select default
}

deploy_test() {
  tofu init -input=false
  # A workspace keeps a separate state file: your own stack is untouched.
  tofu workspace select -or-create ci
  # Destroy on exit, even if apply or the smoke test fails.
  trap cleanup EXIT
  tofu apply -auto-approve -input=false "${CI_VARS[@]}"

  local url
  url="$(tofu output -raw url)"

  # Wait up to 20 s for the load balancer to answer.
  for _ in $(seq 1 20); do
    if curl -fsS "$url" >/dev/null 2>&1; then break; fi
    sleep 1
  done

  # Six requests should reach at least two different web containers.
  local seen
  seen="$(for _ in $(seq 1 6); do curl -fsS "$url"; done | sort -u | wc -l)"
  echo "Distinct web containers that answered: $seen"
  [ "$seen" -ge 2 ]
}

case "${1:-check}" in
  check) check ;;
  deploy-test) deploy_test ;;
  *)
    echo "usage: $0 check|deploy-test" >&2
    exit 2
    ;;
esac

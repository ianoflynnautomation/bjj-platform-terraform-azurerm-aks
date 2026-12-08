#!/usr/bin/env bash
# Start/stop AKS clusters for cost savings on persistent envs.
# Usage:
#   ./aks-power.sh stop staging
#   ./aks-power.sh start staging
#   ./aks-power.sh status staging
#
# AKS stop keeps disks/IPs/storage but kills the VMs. ~$5-15/mo per env
# while stopped vs ~$60-100/mo running. Use for staging; dev should be
# destroyed entirely (terraform destroy) for true zero cost.
set -euo pipefail

ACTION="${1:-}"
ENV="${2:-}"

case "$ENV" in
  dev) RG="rg-bjj-platform-dev-sdc-01";  CLUSTER="aks-bjj-platform-dev-sdc-01"  ;;
  stg|staging) RG="rg-bjj-platform-stg-sdc-01";  CLUSTER="aks-bjj-platform-stg-sdc-01"  ;;
  prod) RG="rg-bjj-platform-prod-sdc-01"; CLUSTER="aks-bjj-platform-prod-sdc-01" ;;
  *) echo "Usage: $0 {start|stop|status} {dev|staging|prod}" >&2; exit 1 ;;
esac

case "$ACTION" in
  stop)   az aks stop  -g "$RG" -n "$CLUSTER" ;;
  start)  az aks start -g "$RG" -n "$CLUSTER" ;;
  status) az aks show  -g "$RG" -n "$CLUSTER" --query "{state:powerState.code, k8s:kubernetesVersion, nodes:agentPoolProfiles[].{name:name,count:count,size:vmSize}}" -o jsonc ;;
  *) echo "Usage: $0 {start|stop|status} {dev|staging|prod}" >&2; exit 1 ;;
esac

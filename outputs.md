1. GitHub repo secrets — update these

  ┌────────────────────────┬──────────────────────────────────────────────────────────────────────┬──────────────────────────────┐
  │     GitHub secret      │                                Set to                                │            Source            │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ AZURE_TENANT_ID        │ 01b41838-a123-48a9-9aaf-91a8d640ff68                                 │ bjj_platform_spa_msal_tenant_id  │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ AZURE_SUBSCRIPTION_ID  │ 58d40cf2-ef54-4b19-b24d-41576509400c                                 │ tfvars (unchanged)           │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ AZURE_CLIENT_ID (repo  │                                                                      │ gha_pr_env_identity_client_i │
  │ + development env)     │ 5387f22c-910d-4775-b136-7d66873af1e5                                 │ d — workload identity for GH │
  │                        │                                                                      │  Actions OIDC                │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ VITE_APP_MSAL_CLIENT_I │ d0965be0-458f-44de-8680-1e75f1906db3                                 │ bjj_platform_spa_client_id       │
  │ D                      │                                                                      │                              │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ VITE_APP_MSAL_AUTHORIT │ https://login.microsoftonline.com/01b41838-a123-48a9-9aaf-91a8d640ff │ tenant ID                    │
  │ Y                      │ 68                                                                   │                              │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ VITE_APP_MSAL_API_SCOP │ api://bjjeire-api-dev/.default                                       │ derived from                 │
  │ E                      │                                                                      │ bjj_platform_api_audience        │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ CLOUDFLARE_API_TOKEN   │ (your purge-scoped token)                                            │ already updated 18h ago ✓    │
  ├────────────────────────┼──────────────────────────────────────────────────────────────────────┼──────────────────────────────┤
  │ CLOUDFLARE_ZONE_ID     │ (zone ID for bjjeire.com)                                            │ from Cloudflare dashboard,   │
  │                        │                                                                      │ unchanged                    │
  └────────────────────────┴──────────────────────────────────────────────────────────────────────┴──────────────────────────────┘

  Update via gh CLI:
  cd /Users/ianoflynn/Sources/BjjEire

  gh secret set AZURE_TENANT_ID            --body "01b41838-a123-48a9-9aaf-91a8d640ff68"
  gh secret set AZURE_CLIENT_ID            --body "5387f22c-910d-4775-b136-7d66873af1e5"
  gh secret set AZURE_CLIENT_ID            --body "5387f22c-910d-4775-b136-7d66873af1e5" --env development
  gh secret set VITE_APP_MSAL_CLIENT_ID    --body "d0965be0-458f-44de-8680-1e75f1906db3"
  gh secret set VITE_APP_MSAL_AUTHORITY    --body "https://login.microsoftonline.com/01b41838-a123-48a9-9aaf-91a8d640ff68"
  gh secret set VITE_APP_MSAL_API_SCOPE    --body "api://bjjeire-api-dev/.default"

  2. Bootstrap tfvars (bjjeire-terraform-gitops-flux-bootstrap/environments/dev/terraform.tfvars)

  Almost everything already correct — bootstrap reads via data sources, so it picks up the new cluster automatically. One blank:

  oauth2_proxy_allowed_group_id = ""   # ← needs the Object ID of grp-bjjeire-aks-admins

  Get it:
  az ad group show --group "grp-bjjeire-aks-admins" --query id -o tsv

  Then update:
  oauth2_proxy_allowed_group_id = "<object-id-from-above>"

  3. KV — secrets you must manually add

  The AKS terraform populated 13 secrets automatically (cloudflare token, github-app-, grafana, oauth2-proxy, sops, ssh keys,
  bjj-api-azuread-, bjj-donation-bitcoin-address). But the bjj-platform ExternalSecrets need two more that terraform doesn't create:

  KV=kv-bjjplatform-dev-sdc

  # GitHub PAT with read:packages (for ghcr-pull-secret dockerconfigjson)
  az keyvault secret set --vault-name $KV --name ghcr-pat \
    --value '<github-PAT-with-read:packages>'

  # MongoDB root password (generate)
  az keyvault secret set --vault-name $KV --name bjj-mongodb-root-password \
    --value "$(openssl rand -base64 24)"

  4. 🐛 Bug: KV secret name mismatch

  This will silently break the bjj-api pod startup unless you fix it.

  ┌────────────────────────────────────────┬─────────────────────────────────┐
  │ ExternalSecret (gitops) expects KV key │ Terraform actually wrote KV key │
  ├────────────────────────────────────────┼─────────────────────────────────┤
  │ bjj-azure-ad-tenant-id                 │ bjj-api-azuread-tenant-id       │
  ├────────────────────────────────────────┼─────────────────────────────────┤
  │ bjj-azure-ad-client-id                 │ bjj-api-azuread-client-id       │
  ├────────────────────────────────────────┼─────────────────────────────────┤
  │ bjj-azure-ad-audience                  │ bjj-api-azuread-audience        │
  └────────────────────────────────────────┴─────────────────────────────────┘

  Pick one side and align. Cleanest: update the gitops side to match the terraform-managed names so the secrets flow automatically.

  Want me to fix the gitops ExternalSecret to use bjj-api-azuread-*? Or do you prefer to rename the terraform side?

  5. Cluster ConfigMap cluster-config — automatic

  The Flux bootstrap terraform's cluster-config ConfigMap pulls OAUTH2_PROXY_CLIENT_ID from a data source
  (data.azuread_application.oauth2_proxy.client_id) which looks up the app by display name oauth2-proxy-${aks_cluster_name}. As long
  as your AKS terraform created an app with that display name (it did — oauth2_proxy_client_id = d6636e12-... is in your outputs), the
   bootstrap will auto-pick it up on next apply. Nothing for you to set manually.

  6. Quick verification

  After updating, check these match across the boundary:

  # KV has all needed secrets
  az keyvault secret list --vault-name kv-bjjplatform-dev-sdc --query "[].name" -o tsv

  # GitHub repo secrets list
  gh secret list -R ianoflynnautomation/bjj-platform

  Expected KV secrets after manual additions:
  aks-private-ssh-key, aks-public-ssh-key,
  bjj-api-azuread-audience, bjj-api-azuread-client-id, bjj-api-azuread-tenant-id,
  bjj-donation-bitcoin-address,
  bjj-mongodb-root-password,           ← manual
  cloudflare-api-token,
  ghcr-pat,                             ← manual
  github-app-id, github-app-installation-id, github-app-private-key,
  grafana-admin-password,
  oauth2-proxy-client-secret, oauth2-proxy-cookie-secret,
  private-email-address,
  sops-encryption-key (key, not secret — shows separately)

  Order of operations now

  1. Fill in oauth2_proxy_allowed_group_id in bootstrap tfvars
  2. Update the 6 GitHub secrets above
  3. Add the 2 manual KV secrets (ghcr-pat, bjj-mongodb-root-password)
  4. Decide which side to rename for the bjj-azure-ad vs bjj-api-azuread mismatch — tell me and I'll edit
  5. Apply the Flux bootstrap: cd /Users/ianoflynn/bjjeire-terraform-gitops-flux-bootstrap && terraform apply
  -var-file=environments/dev/terraform.tfvars
  6. Watch Flux: flux get hr -A -w

✻ Worked for 1m 24s

──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
❯
──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
  ? for shortcuts                                                                    Update available! Run: brew upgrade claude-code

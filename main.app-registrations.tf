module "bjj_platform_app_registrations" {
  source = "./modules/bjj-platform-app-registrations"

  environment   = var.environment
  name_prefixes = var.app_registration_name_prefixes
  owners        = var.app_registration_owner_object_ids

  # The identifier URI keeps its own name, so renaming the display names does
  # not change the sign-in audience (bjj-platform spec 009, ADR-0028).
  api_audience_name = var.app_registration_api_audience_name

  microsoft_graph_resource_access = var.microsoft_graph_resource_access

  api_oauth2_permission_scopes = var.api_oauth2_permission_scopes
  api_app_roles                = var.api_app_roles
  api_optional_claims          = var.api_optional_claims

  group_membership_claims = var.app_registration_group_membership_claims
  spa_redirect_uris       = var.spa_redirect_uris
}

# The module was renamed with the platform (bjj-platform spec 009). A replaced
# app registration gets new client ids and loses every consent, so it moves by
# address instead.
moved {
  from = module.bjjeire_app_registrations
  to   = module.bjj_platform_app_registrations
}

output "bjj_platform_api_client_id" {
  description = "Client ID of the bjj-platform-api app registration. Used by the API JWT validation and the SPA's MSAL_API_SCOPE."
  value       = module.bjj_platform_app_registrations.api_client_id
}

output "bjj_platform_spa_client_id" {
  description = "Client ID of the bjj-platform-spa app registration. Used as VITE_APP_MSAL_CLIENT_ID."
  value       = module.bjj_platform_app_registrations.spa_client_id
}

output "bjj_platform_api_audience" {
  description = "Application ID URI of the bjj-platform-api app registration (still api://bjjeire-api-<env>; the identifier URI is not renamed). Used as VITE_APP_MSAL_API_SCOPE (with /access_as_user appended) and as the API's AzureAd__Audience."
  value       = module.bjj_platform_app_registrations.api_audience
}

output "bjj_platform_spa_msal_tenant_id" {
  description = "Tenant ID for the SPA's MSAL config. Used as VITE_APP_MSAL_TENANT_ID; the SPA composes the authority URL in code."
  value       = data.azurerm_client_config.current.tenant_id
}

output "bjj_platform_tests_client_id" {
  description = "Client ID of the bjj-platform-tests app registration. Consumed by CI/local tests as AZURE_TESTS_CLIENT_ID for the client-credentials flow. When github_manage_actions_oidc is true, this stack writes it to GitHub Actions secrets."
  value       = module.bjj_platform_app_registrations.tests_client_id
}

output "bjj_platform_tests_client_secret" {
  description = "Client secret of the bjj-platform-tests app registration. Consumed by CI/local tests as AZURE_TESTS_CLIENT_SECRET for the client-credentials flow. Stored in Key Vault — do not print to logs."
  value       = module.bjj_platform_app_registrations.tests_client_secret
  sensitive   = true
}

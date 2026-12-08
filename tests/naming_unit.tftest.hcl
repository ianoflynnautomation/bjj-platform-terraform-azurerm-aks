# Covers: #9181, #9187 (bjj-platform spec 009, ADR-0028).
#
# The platform's infrastructure names say bjj-platform, but the Entra API
# audience stays api://bjjeire-api-<env>: changing it changes the sign-in
# contract (spec 009 § Out of scope). The other unit files replace the
# app-registrations module with fixed outputs, so an audience assertion there
# cannot fail. This file runs the module itself, against a mocked azuread.

mock_provider "azurerm" {
  override_during = plan

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "11111111-1111-1111-1111-111111111111"
      client_id       = "22222222-2222-2222-2222-222222222222"
      object_id       = "33333333-3333-3333-3333-333333333333"
      subscription_id = "00000000-0000-0000-0000-000000000000"
    }
  }

  mock_data "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-state-test-weu-01/providers/Microsoft.Storage/storageAccounts/stakstestweu01"
    }
  }
}

mock_provider "azuread" {
  override_during = plan

  mock_data "azuread_group" {
    defaults = {
      object_id = "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"
    }
  }
}

mock_provider "cloudflare" {
  override_during = plan
}

mock_provider "github" {
  override_during = plan
}

override_module {
  target = module.rg
  outputs = {
    name        = "rg-aks-test-weu-01"
    location    = "switzerlandnorth"
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01"
  }
}

override_module {
  target = module.nat_gateway
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/natGateways/natgw-aks-test-staging-weu-01"
  }
}

override_module {
  target = module.virtual_network
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/virtualNetworks/vnet-aks-test-weu-01"
    subnets = {
      system = {
        resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/virtualNetworks/vnet-aks-test-weu-01/subnets/SystemSubnet"
      }
      workload = {
        resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/virtualNetworks/vnet-aks-test-weu-01/subnets/RunnerSubnet"
      }
      private_endpoints = {
        resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/virtualNetworks/vnet-aks-test-weu-01/subnets/PrivateEndpointSubnet"
      }
    }
  }
}

override_module {
  target = module.kv_private_dns_zone
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
  }
}

override_module {
  target = module.cluster_identity
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-cp-staging-swn"
  }
}

override_module {
  target = module.aks
  outputs = {
    resource_id                    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks-test-weu-01/providers/Microsoft.ContainerService/managedClusters/aks-test-staging-weu-01"
    oidc_issuer_profile_issuer_url = "https://switzerlandnorth.oic.prod-aks.azure.com/11111111-1111-1111-1111-111111111111/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa/"
  }
}

override_module {
  target = module.workload_node_pools["apps"]
}

override_module {
  target = module.workload_node_pools["runners"]
}

override_module {
  target = module.workload_identities
  outputs = {
    principal_ids = {
      external_secrets  = "aaaaaaaa-0000-0000-0000-000000000001"
      api               = "aaaaaaaa-0000-0000-0000-000000000002"
      seeder            = "aaaaaaaa-0000-0000-0000-000000000003"
      flux              = "aaaaaaaa-0000-0000-0000-000000000004"
      tests_runner      = "aaaaaaaa-0000-0000-0000-000000000005"
      gha_terraform     = "aaaaaaaa-0000-0000-0000-000000000006"
      gha_pr_env        = "aaaaaaaa-0000-0000-0000-000000000007"
      gha_atest_history = "aaaaaaaa-0000-0000-0000-000000000008"
    }
    client_ids = {
      external_secrets  = "bbbbbbbb-0000-0000-0000-000000000001"
      api               = "bbbbbbbb-0000-0000-0000-000000000002"
      seeder            = "bbbbbbbb-0000-0000-0000-000000000003"
      flux              = "bbbbbbbb-0000-0000-0000-000000000004"
      tests_runner      = "bbbbbbbb-0000-0000-0000-000000000005"
      gha_terraform     = "bbbbbbbb-0000-0000-0000-000000000006"
      gha_pr_env        = "bbbbbbbb-0000-0000-0000-000000000007"
      gha_atest_history = "bbbbbbbb-0000-0000-0000-000000000008"
    }
  }
}

override_module {
  target = module.key_vault
  outputs = {
    uri = "https://kv-aks-test-weu-01.vault.azure.net/"
    keys = {
      sops-encryption-key = {
        id = "https://kv-aks-test-weu-01.vault.azure.net/keys/sops-encryption-key/00000000000000000000000000000000"
      }
    }
  }
}

override_module {
  target = module.storage_images
  outputs = {
    fqdn = {
      blob = "staksimagestest01.blob.core.windows.net"
    }
  }
}

override_module {
  target = module.app_reg_oauth2_proxy
  outputs = {
    id        = "/applications/cccccccc-0000-0000-0000-000000000020"
    client_id = "cccccccc-0000-0000-0000-000000000021"
  }
}

override_module {
  target = module.budget
}

override_module {
  target = module.entra_diagnostic_setting
}

override_module {
  target = module.cloudflare_access_idp
  outputs = {
    tests_service_token_enabled       = false
    tests_service_token_client_id     = null
    tests_service_token_client_secret = null
  }
}

override_module {
  target = module.cloudflare_zone
}

variables {
  subscription_id                     = "00000000-0000-0000-0000-000000000000"
  private_email                       = "test@example.com"
  resource_group_name                 = "rg-aks-test-weu-01"
  environment                         = "staging"
  storage_account_name                = "stakstestweu01"
  state_resource_group_name           = "rg-state-test-weu-01"
  aks_cluster_name                    = "aks-test-staging-weu-01"
  cloudflare_api_token                = "test-cloudflare-token"
  github_app_id                       = "1"
  github_app_installation_id          = "1"
  github_app_private_key              = <<-EOT
    -----BEGIN TESTING PRIVATE KEY-----
    not-a-real-key
    -----END TESTING PRIVATE KEY-----
  EOT
  github_token                        = "test-github-token"
  ghcr_pat                            = "test-ghcr-pat"
  github_org                          = "example-org"
  github_repo                         = "example-terraform"
  storage_images_account_name         = "staksimagestest01"
  kv_name                             = "kv-aks-test-weu-01"
  vnet_name                           = "vnet-aks-test-weu-01"
  vnet_address_space                  = ["10.20.0.0/16"]
  aks_ssh_key_rsa_bits                = 2048
  enable_cloudflare_tunnel            = false
  enable_cloudflare_origin_lockdown   = false
  spa_redirect_uris                   = ["https://test.example.com/"]
  aks_rbac_aad_admin_group_object_ids = ["bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb"]
}

run "platform_resources_default_to_bjj_platform_names" {
  command = plan

  assert {
    condition = (
      var.app_registration_name_prefixes.api == "bjj-platform-api"
      && var.app_registration_name_prefixes.spa == "bjj-platform-spa"
      && var.app_registration_name_prefixes.tests == "bjj-platform-tests"
    )
    error_message = "App registration display names must default to bjj-platform-{api,spa,tests}-<env>."
  }

  assert {
    condition = (
      var.api_identity_name_prefix == "uami-bjj-platform-api-"
      && var.seeder_identity_name_prefix == "uami-bjj-platform-seeder-"
    )
    error_message = "UAMI name prefixes must default to uami-bjj-platform-{api,seeder}-."
  }

  assert {
    condition = (
      var.cloudflare_access_app_name_prefix == "bjj-platform-"
      && var.cloudflare_tunnel_name_prefix == "bjj-platform-"
      && var.cloudflare_tests_service_token_name_prefix == "bjj-platform-tests-"
    )
    error_message = "Cloudflare name prefixes must default to bjj-platform- and bjj-platform-tests-."
  }
}

run "api_audience_keeps_the_bjjeire_identifier_uri" {
  command = plan

  assert {
    condition     = module.bjj_platform_app_registrations.api_audience == "api://bjjeire-api-staging"
    error_message = "The API identifier URI and audience must stay api://bjjeire-api-<env> when the display name is renamed (spec 009 Out of scope, ADR-0028 keep list)."
  }

  assert {
    condition     = output.bjj_platform_api_audience == "api://bjjeire-api-staging"
    error_message = "The bjj_platform_api_audience output must carry the unchanged audience."
  }
}

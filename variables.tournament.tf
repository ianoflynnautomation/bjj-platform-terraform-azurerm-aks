# Tournament registration (bjj-platform specs/001-tournament-registration).
#
# Every default below is a placeholder, not a real tenant or key. They exist so
# the Key Vault secret names and the gitops wiring can be put in place before
# the external tenant and the Stripe account are ready. Real values arrive as
# TF_VAR_* (Stripe) or in environments/<env>/terraform.tfvars (tenant).

variable "competitor_tenant_id" {
  type        = string
  description = "Tenant ID of the Entra External ID tenant that holds competitor accounts. Separate from the workforce tenant this stack authenticates against. The all-zero default is a placeholder until that tenant exists."
  default     = "00000000-0000-0000-0000-000000000000"
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.competitor_tenant_id))
    error_message = "competitor_tenant_id must be a GUID."
  }
}

variable "competitor_api_audience" {
  type        = string
  description = "Application ID URI of the competitor-facing API registration in the external tenant. The bjj-platform-api validates competitor tokens against it. The all-zero default is a placeholder."
  default     = "api://00000000-0000-0000-0000-000000000000"
  nullable    = false

  validation {
    condition     = startswith(var.competitor_api_audience, "api://") || startswith(var.competitor_api_audience, "https://")
    error_message = "competitor_api_audience must start with api:// or https://."
  }
}

variable "stripe_secret_key" {
  type        = string
  description = "Stripe secret key used by the bjj-platform-api for tournament entry fees. Pass as TF_VAR_stripe_secret_key. The default is a non-functional placeholder."
  default     = "sk_test_REPLACE_ME"
  sensitive   = true
  nullable    = false

  validation {
    condition     = can(regex("^(sk|rk)_(test|live)_", var.stripe_secret_key))
    error_message = "stripe_secret_key must be a Stripe secret or restricted key (sk_test_, sk_live_, rk_test_ or rk_live_)."
  }
}

variable "stripe_webhook_secret" {
  type        = string
  description = "Stripe webhook signing secret for the bjj-platform-api webhook endpoint. Pass as TF_VAR_stripe_webhook_secret. The default is a non-functional placeholder."
  default     = "whsec_REPLACE_ME"
  sensitive   = true
  nullable    = false

  validation {
    condition     = startswith(var.stripe_webhook_secret, "whsec_")
    error_message = "stripe_webhook_secret must start with whsec_."
  }
}

variable "stripe_shop_webhook_secret" {
  type        = string
  description = "Stripe webhook signing secret for the bjj-platform-api shop endpoint, /api/v1/order/stripe-webhook (bjj-platform ADR-0016). Pass as TF_VAR_stripe_shop_webhook_secret. The default is a non-functional placeholder."
  default     = "whsec_REPLACE_ME"
  sensitive   = true
  nullable    = false

  validation {
    condition     = startswith(var.stripe_shop_webhook_secret, "whsec_")
    error_message = "stripe_shop_webhook_secret must start with whsec_."
  }
}

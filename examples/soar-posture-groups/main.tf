## Example: create the static groups used by the Jamf Connector for Falcon Fusion SOAR Actions.
##
## Credentials come from a Jamf Account integration with Inventory > Device groups
## (Create, Read, Update, Delete). Set the variables with TF_VAR_* environment variables or a
## .tfvars file. Never commit the client secret.
terraform {
  required_providers {
    jamfplatform = {
      source  = "jamf/jamfplatform"
      version = ">= 1.8.0"
    }
  }
}

variable "jamfplatform_base_url" {
  description = "Platform API gateway, for example https://us.api.jamfcloud.com"
  type        = string
}

variable "jamfplatform_client_id" {
  type = string
}

variable "jamfplatform_client_secret" {
  type      = string
  sensitive = true
}

variable "jamfplatform_environment_id" {
  description = "The Platform environment the integration targets."
  type        = string
}

provider "jamfplatform" {
  alias          = "jpro"
  base_url       = var.jamfplatform_base_url
  client_id      = var.jamfplatform_client_id
  client_secret  = var.jamfplatform_client_secret
  environment_id = var.jamfplatform_environment_id
}

module "soar_posture_groups" {
  source = "../../modules/management-macOS-soar-posture-groups"
  providers = {
    jamfplatform.jpro = jamfplatform.jpro
  }
}

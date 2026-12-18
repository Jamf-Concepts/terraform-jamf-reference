## Call Terraform provider
terraform {
  required_providers {
    jamfplatform = {
      source                = "jamf/jamfplatform"
      version               = ">= 1.8.0"
      configuration_aliases = [jamfplatform.jpro]
    }
  }
}

## Static computer groups for the Jamf Connector for Falcon Fusion SOAR Actions.
##
## The SOAR posture workflow adds a Mac to the static group named
## "Jamf SOAR - <detection name without the 'Jamf: ' prefix>". A missing group makes the workflow
## fail on the first Mac, so each name below must match one of the SOAR app's eight posture rules
## exactly (jamf-foundry-crowdstrike-soar, functions/jamf-response/correlation_rules).
##
## The SOAR app owns the membership: it adds Macs and empties every "Jamf SOAR - " group daily.
## "members" is deliberately not set, because the provider leaves existing members untouched
## when it is omitted.
locals {
  soar_posture_groups = {
    filevault_disabled   = "Jamf SOAR - FileVault disabled on managed Mac"
    sip_disabled         = "Jamf SOAR - System Integrity Protection disabled on managed Mac"
    firewall_disabled    = "Jamf SOAR - application firewall disabled on managed Mac"
    gatekeeper_disabled  = "Jamf SOAR - Gatekeeper not enforcing on managed Mac"
    autologin_enabled    = "Jamf SOAR - automatic login enabled on managed Mac"
    device_unsupervised  = "Jamf SOAR - managed Mac is not supervised"
    device_stale_checkin = "Jamf SOAR - managed Mac has not checked in for 14+ days"
    macos_version_old    = "Jamf SOAR - managed Mac below minimum supported macOS major version"
  }
}

## Create Static Groups
resource "jamfplatform_device_group" "group_soar_posture" {
  provider    = jamfplatform.jpro
  for_each    = local.soar_posture_groups
  name        = each.value
  description = "Used by the Jamf Connector for Falcon Fusion SOAR Actions. The posture workflow fills this group and clears it daily. Do not edit its members by hand."
  group_type  = "static"
  device_type = "computer"
}

**This module requires Jamf Platform API credentials.**

Running this will:

- Create eight empty static computer groups named `Jamf SOAR - <rule>`, one for each posture detection rule of the Jamf Connector for Falcon Fusion SOAR Actions:
  - `Jamf SOAR - FileVault disabled on managed Mac`
  - `Jamf SOAR - System Integrity Protection disabled on managed Mac`
  - `Jamf SOAR - application firewall disabled on managed Mac`
  - `Jamf SOAR - Gatekeeper not enforcing on managed Mac`
  - `Jamf SOAR - automatic login enabled on managed Mac`
  - `Jamf SOAR - managed Mac is not supervised`
  - `Jamf SOAR - managed Mac has not checked in for 14+ days`
  - `Jamf SOAR - managed Mac below minimum supported macOS major version`

It does not create any policy. Scope your own one-off policy to each group that you want the posture workflow to fix. Use a policy and not a configuration profile, because the app empties every `Jamf SOAR - ` group once a day.

## Scope and testing

The groups are created empty and nothing is scoped to them, so applying this module changes no device. To test it, apply it and check that the eight groups exist in Jamf Pro with no members. To remove them again, run `terraform destroy` with the same variables; the integration also needs Device groups: Delete.

## Notes

- **Names must stay exact.** The SOAR posture workflow finds a group by its exact name. If a group is missing, the workflow fails on the first Mac it handles.
- **Membership belongs to the SOAR app.** The module leaves `members` unset, and the provider leaves existing members untouched when it is omitted, so applying again will not undo the app's work.
- **Existing groups.** Jamf Pro group names are unique. If a group with one of these names was already created by hand, the apply fails on the name collision. Delete it, or import it into state first.

## Permissions

The Jamf Account integration that runs this module needs:

| Category | Permission | Actions | Why |
| -------- | ---------- | ------- | --- |
| Inventory | Device groups | Create, Read, Update, Delete | Create the groups. Read returns each group's ID. Delete lets a failed run clean up. |

**Scope level.** Jamf lists device groups under Platform environment scope, and the provider's own docs say only Blueprints, Compliance Benchmarks and AI Governance require a Platform environment. The provider also accepts a Tenant-level integration through `tenant_id`. The root `providers.tf` sets whichever of `jamfplatform_environment_id` or `jamfplatform_tenant_id` is non-empty. A Tenant-level integration has been used to create all eight groups, once Device groups: Create was ticked.

## Source of the names

The names come from the rule names in `jamf-foundry-crowdstrike-soar` (`functions/jamf-response/correlation_rules/*.yaml`). The workflow builds the group name as `Jamf SOAR - ` plus the rule name without its `Jamf: ` prefix (`workflows/Jamf_respond_to_posture_detection.yml`). If the SOAR app adds, renames or removes a rule, update `locals.soar_posture_groups` in `main.tf` to match.

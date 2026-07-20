# terraform-f5os-license — thin, total renderer for a single f5os_license resource.
#
# Standalone module: one keystone resource named "this", no children, no for_each — the
# provider models this resource as three flat, top-level arguments with no nested/child
# collection to iterate over.
#
# Platform context: applies identically to both a VELOS chassis partition and an rSeries
# appliance — f5os_license's schema carries no platform-specific argument. License
# activation/deactivation is a device-wide operation on whichever target the in-scope f5os
# provider instance is authenticated against.
#
# registration_key and addon_keys are declared as their own top-level sensitive = true
# variables rather than fields of a single wrapping object, mirroring
# terraform-f5os-partition-change-password's precedent for a small, flat, mostly-sensitive
# resource — Terraform cannot mark a single nested attribute of an object-typed variable
# sensitive, and 2 of this resource's 3 arguments are provider-marked Sensitive. No
# try(...)/dynamic block is needed: every argument is a flat top-level variable reference,
# not a nested object field.

resource "f5os_license" "this" {
 registration_key = var.registration_key
 addon_keys = var.addon_keys
 license_server = var.license_server
}

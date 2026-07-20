variable "registration_key" {
 description = <<-EOT
 The base registration key from a license server for the device license
 activation, per the f5os_license provider schema's registration_key
 argument (Required, String, Sensitive).

 sensitive = true: kept out of CLI output, plan diffs, and logs. Source
 this value from a secret manager or other out-of-band mechanism — never a
 literal committed to a checked-in.tfvars file. No default is provided;
 F5OS has no implicit "unlicensed but functional" fallback, so this value
 must always be supplied explicitly.

 Applies identically to a VELOS chassis partition or an rSeries appliance
 target — f5os_license's schema carries no platform-specific argument;
 license activation/deactivation is a device-wide operation on whichever
 target the in-scope provider instance is authenticated against.
 EOT
 type = string
 sensitive = true
}

variable "addon_keys" {
 description = <<-EOT
 The additional registration keys from a license server for the device
 license activation, per the f5os_license provider schema's addon_keys
 argument (Optional, List of String, Sensitive).

 sensitive = true: kept out of CLI output, plan diffs, and logs, matching
 the provider's own Sensitive designation on this argument. Source from a
 secret manager or other out-of-band mechanism — never literals committed
 to a checked-in.tfvars file.

 Defaults to null (omitted from the request) rather than an empty list —
 no add-on keys are assumed by this module; the caller must supply the
 exact set of add-on keys required for the licensed feature set.
 EOT
 type = list(string)
 default = null
 sensitive = true
}

variable "license_server" {
 description = <<-EOT
 The license server URL, per the f5os_license provider schema's
 license_server argument (Optional, String).

 Not sensitive on its own — a server URL is not a credential — so this is
 deliberately kept out of the sensitive registration_key/addon_keys
 variables rather than folded into a single wrapping object that would
 force this field sensitive by association (Terraform cannot mark a
 single nested attribute of an object-typed variable sensitive; see this
 module's README "Architecture Notes" for the full rationale).

 Defaults to null, leaving the provider's own default license server
 endpoint in effect. Set explicitly only when activation must be routed
 through a specific license server (e.g. an on-premises license server
 rather than F5's hosted default).
 EOT
 type = string
 default = null
}

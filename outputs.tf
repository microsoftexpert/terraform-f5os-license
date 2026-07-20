output "id" {
 description = "Provider-internal identifier for the f5os_license resource."
 value = f5os_license.this.id
}

output "license_server" {
 description = "The license server this activation was configured against (echoes var.license_server; null if the provider's own default endpoint was used). Informational only — not a secret-shaped value."
 value = f5os_license.this.license_server
}

# registration_key and addon_keys are deliberately never emitted as module outputs — not even
# marked sensitive = true. Neither the base registration key nor any add-on key should persist
# in any state-derived output beyond what the provider itself already stores in resource state.
# f5os_license exposes no "name" attribute (id is the only Read-Only attribute in the schema),
# so no name output is emitted — see the module README's "Schema notes that bite."

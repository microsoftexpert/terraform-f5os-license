terraform {
 required_version = ">= 1.12.0"

 required_providers {
 f5os = {
 source = "F5Networks/f5os"
 version = "~> 1.10"
 }
 }
}

# No provider "f5os" block here by design. Auth, target-device address, and
# platform-instance context (host/username/password against a single VELOS
# chassis controller or rSeries appliance) are caller/root-module concerns —
# this module assumes a single already-authenticated f5os provider instance
# is already in scope, targeting the device whose license this module
# activates/deactivates.

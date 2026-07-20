# 🔵 F5OS **License** Terraform Module

> Manages license activation and deactivation (`f5os_license`) on an F5OS platform — VELOS chassis controller or rSeries appliance — targeting the `F5Networks/f5os` provider `~> 1.10` (verified against v1.12.0).

![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.12.0-7B42BC?style=flat-square)
![Provider](https://img.shields.io/badge/f5os-~%3E1.10-E4002B?style=flat-square)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB?style=flat-square)
![Type](https://img.shields.io/badge/type-standalone-8957E5?style=flat-square)
![Resources](https://img.shields.io/badge/resources-1-2E7D32?style=flat-square)
![Posture](https://img.shields.io/badge/posture-plan--only-1B2A4A?style=flat-square)

---

## 🧩 Overview

- 🏷️ Manages exactly one `f5os_license` resource — device-wide license activation/deactivation via `registration_key`, optional `addon_keys`, and an optional `license_server`.
- 🧱 Standalone module: single keystone resource named `this`, no children, no `for_each` inside the module boundary — the schema is three flat arguments with no nested collection.
- 🌐 Applies identically to a VELOS chassis controller or an rSeries appliance — the `f5os_license` schema carries no platform-specific argument; activation is a device-wide operation, not scoped to an individual chassis partition.
- 🔒 Two of the three arguments (`registration_key`, `addon_keys`) are provider-marked **Sensitive** — this module declares them as their own dedicated `sensitive = true` variables rather than folding them into a single wrapping object (see "Schema notes that bite").
- 🚫 No sibling family — licensing is its own standalone domain in the F5OS catalog with no other module sharing its keystone resource. It typically precedes chassis-partition (`terraform-f5os-partition`) and tenant (`terraform-f5os-tenant`) deployment, since unlicensed capacity may not support the intended partition/tenant footprint, but no sibling module consumes this module's outputs by id or name.

> 💡 **Why it matters:** an F5OS device cannot run its intended tenant/partition capacity unlicensed — activating the correct base and add-on entitlements is normally the first action taken against a freshly racked VELOS chassis controller or rSeries appliance, before any partition or tenant workload is provisioned.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

Licensing has no sibling module in the traditional sense (no other `terraform-f5os-*` module shares this keystone resource), so there is no true family DAG to render. The diagram below instead shows the device-level relationship this leaf module has to the platform and to the downstream domains whose provisioning it gates — included because it directly illustrates the "licensing precedes tenant/partition deployment" ordering called out above.

```mermaid
graph LR
 LICENSE["terraform-f5os-license"]:::this
 TENANT["terraform-f5os-tenant"]:::sibling
 TENANTIMG["terraform-f5os-tenant-image"]:::sibling
 PARTITION["terraform-f5os-partition (VELOS only)"]:::sibling
 PLATFORM["F5OS platform (VELOS chassis controller or rSeries appliance)"]:::target

 LICENSE -->|"activates license directly against"| PLATFORM
 PLATFORM -->|"licensed capacity gates"| TENANT
 PLATFORM -->|"licensed capacity gates"| PARTITION
 TENANTIMG -->|"stages image independently of licensing"| TENANT

 classDef this fill:#E4002B,color:#ffffff,stroke:#8f0016,stroke-width:1px;
 classDef target fill:#1B2A4A,color:#ffffff,stroke:#0d1626,stroke-width:1px;
 classDef sibling fill:#E8E8E8,color:#1a1a1a,stroke:#b5b5b5,stroke-width:1px;
```

`terraform-f5os-license` (red) is a leaf module that activates directly against the target F5OS
device (navy) — it has no upstream dependency on any other `terraform-f5os-*` module. `terraform-f5os-partition`
and `terraform-f5os-tenant` are shown only to illustrate that the licensed capacity this module
activates gates how much partition/tenant footprint the device can run; neither module consumes
this module's outputs directly, and this module does not consume theirs.

---

## 🧬 What this builds

```mermaid
graph LR
 subgraph Inputs["Inputs"]
 VAR1["var.registration_key (sensitive)"]
 VAR2["var.addon_keys (sensitive)"]
 VAR3["var.license_server"]
 end

 RES["f5os_license.this"]:::this

 subgraph Outputs["Outputs"]
 OUT_ID["id"]
 OUT_SRV["license_server"]
 end

 VAR1 -->|"registration_key"| RES
 VAR2 -->|"addon_keys"| RES
 VAR3 -->|"license_server"| RES
 RES -->|"exposes"| OUT_ID
 RES -->|"exposes"| OUT_SRV

 classDef this fill:#E4002B,color:#ffffff,stroke:#8f0016,stroke-width:1px;
```

**Resource inventory**

| Resource | Terraform address | Cardinality |
|---|---|---|
| `f5os_license` | `f5os_license.this` | Exactly 1 per module call |

---

## ✅ Provider / Versions

| Item | Value |
|---|---|
| Terraform floor | `>= 1.12.0` |
| Provider pin | `F5Networks/f5os` `~> 1.10` — verified against the live Terraform Registry listing; `terraform init` resolved v1.12.0 during authoring, which satisfies this constraint |
| Provider block | None in this module — the caller configures `provider "f5os" {}` once, in the root module, targeting a single already-authenticated VELOS chassis controller or rSeries appliance |
| Platform context | **Both** — VELOS chassis controller and rSeries appliance. `f5os_license`'s schema carries no partition-specific or appliance-specific argument; activation is a device-wide operation on whichever target the in-scope provider instance is authenticated against, not scoped to an individual chassis partition |

**Schema notes that bite** (verified against the live `f5os_license` Argument Reference):

- `registration_key` and `addon_keys` are both documented **Sensitive** in the schema. Because
 the third argument, `license_server`, is not secret-shaped, this module declares all three as
 flat top-level variables rather than fields of one wrapping `object` — Terraform cannot mark
 a single nested attribute of an object-typed variable sensitive, and wrapping all three would
 force `license_server` sensitive by association. This is a deliberate deviation from the
 single-wrapping-object pattern used by `terraform-f5os-vlan`/`terraform-f5os-tenant-image` (see
 "Architecture Notes").
- `id` is the **only** Read-Only attribute the schema exposes — there is no `name` attribute on
 `f5os_license`, unlike `f5os_vlan` or `f5os_tenant_image`. This module's outputs reflect that:
 `id` plus an echo of `license_server`, nothing more.
- The fetched Argument Reference does not surface an explicit `(Requires replacement)` annotation
 on any argument, but changing `registration_key` in practice re-activates the device against a
 different license — confirm actual in-place-update behavior against a real `terraform plan`
 before assuming it is a routine, low-impact change on a production device.
- `addon_keys` has no documented default; this module defaults it to `null` (omitted from the
 request) rather than an empty list, matching the provider's own unset behavior.

---

## 🔑 Required F5OS User Role / Chassis Partition Access

Least-privilege role: **`admin`**, per the `f5os_user` resource's documented role set (`role` —
*"Specifies primary role assigned to the user (e.g., admin, operator, user)"*). License
activation/deactivation is a device-identity-level operation — it is not documented as available
under the `operator` role, unlike routine VLAN or tenant management. No F5OS RBAC role name
beyond `admin`/`operator`/`user` is asserted here, since those three are the only values the
provider's own documentation shows as examples; confirm the live RBAC role catalog on the target
platform before granting access, since it may differ per F5OS release.

## F5OS Prerequisites

- F5OS provider `F5Networks/f5os` `~> 1.10`; Terraform `>= 1.12.0`.
- Applies to **both** platform contexts — no partition or appliance-specific prerequisite exists
 for `f5os_license` itself; it activates the whole target device.
- A reachable license server able to validate the supplied `registration_key`/`addon_keys` — F5's
 hosted default, or an on-premises server referenced via `license_server`.
- No VLAN, chassis partition, tenant, or tenant image needs to be staged before this module is
 applied — licensing has no dependency on any other F5OS object in this catalog. It instead
 typically precedes `terraform-f5os-partition` (VELOS) and `terraform-f5os-tenant` deployment.
- The single, already-authenticated `f5os` provider instance in scope must target the chassis
 controller or appliance whose license this module activates/deactivates.

---

## 📁 Module Structure

```
terraform-f5os-license/
├── providers.tf # required_version, F5Networks/f5os ~> 1.10 — no provider {} block
├── variables.tf # registration_key, addon_keys, license_server — 1:1 mapped to the real f5os_license schema
├── main.tf # f5os_license.this — the module's single keystone resource
├── outputs.tf # id, license_server
├── SCOPE.md # lightweight standalone contract — RBAC, prerequisites, emits, gotchas
└── README.md # this file — worked example configurations live in 📚 Example Library below
```

> No separate `examples/` directory ships with this module — every worked configuration is
> captured inline in the 📚 Example Library below, using the module's real variable names.

---

## ⚙️ Quick Start

```hcl
# The caller configures the provider once, elsewhere in the root module:
# provider "f5os" {
# host = var.f5os_host
# username = var.f5os_username
# password = var.f5os_password
# }

module "license" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key # sourced out of band, e.g. TF_VAR_f5os_registration_key
}
```

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| — | — | None. This is a leaf module in the F5OS catalog; it has no upstream dependency on another `terraform-f5os-*` module's output. |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Provider-internal identifier for the `f5os_license` resource | Not consumed by any sibling module — informational/import use |
| `license_server` | The license server this activation was configured against (echoes `var.license_server`) | Not consumed by any sibling module — informational only |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal activation (registration key only)</strong></summary>

The smallest real call — only the one Required argument set.

```hcl
module "license_minimal" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}
```

> 🔒 `registration_key` is `sensitive = true` with no default — source it from a secret manager
> or a CI-injected sensitive variable, never a literal in this file or a checked-in `.tfvars`.

</details>

<details><summary><strong>2 · Activation with add-on keys</strong></summary>

```hcl
module "license_with_addons" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  addon_keys       = var.f5os_addon_keys
}
```

> 🔒 `addon_keys` is also `sensitive = true` — the provider itself marks this argument Sensitive,
> so this module never logs or echoes the actual key values.

</details>

<details><summary><strong>3 · On-premises license server</strong></summary>

```hcl
module "license_onprem_server" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  license_server   = "license.internal.farmcreditcasey.example"
}
```

> ℹ️ `license_server` is not secret-shaped — it is safe to leave visible in plan output, which is
> exactly why this module keeps it out of the sensitive variables rather than wrapping all three
> arguments in one object.

</details>

<details><summary><strong>4 · Full activation (all three arguments)</strong></summary>

```hcl
module "license_full" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  addon_keys       = var.f5os_addon_keys
  license_server   = "license.internal.farmcreditcasey.example"
}
```

</details>

<details><summary><strong>5 · VELOS chassis controller target context</strong></summary>

The module call itself is identical to the rSeries case — only the caller's `provider "f5os" {}`
block (outside this module) changes to point at the VELOS chassis controller's management
endpoint.

```hcl
# provider "f5os" {
# host = var.velos_controller_mgmt_ip
# username = var.f5os_username
# password = var.f5os_password
# }

module "license_velos" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}
```

> 💡 Licensing on a VELOS chassis applies to the controller/chassis as a whole, not to an
> individual chassis partition — there is no partition-scoped variant of this resource.

</details>

<details><summary><strong>6 · rSeries appliance target context</strong></summary>

```hcl
# provider "f5os" {
# host = var.rseries_appliance_mgmt_ip
# username = var.f5os_username
# password = var.f5os_password
# }

module "license_rseries" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}
```

> 💡 `f5os_license` behaves identically on VELOS and rSeries — there is no platform-context
> branch inside this module.

</details>

<details><summary><strong>7 · Sourcing the registration key from an environment variable</strong></summary>

```shell
export TF_VAR_f5os_registration_key="W9XXX-8YYYZ-8KKK7-7PPP2-ZZZZZZ"
```

```hcl
variable "f5os_registration_key" {
  type      = string
  sensitive = true
}

module "license_from_env" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}
```

> 🔒 This is the recommended pattern for CI pipelines — inject via `TF_VAR_*` or a CI secret
> store, never commit the key to a `.tfvars` file tracked in version control.

</details>

<details><summary><strong>8 · Sourcing add-on keys as a list from the caller's own variable</strong></summary>

```hcl
variable "f5os_addon_keys" {
  type      = list(string)
  sensitive = true
  default   = null
}

module "license_addon_list" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  addon_keys       = var.f5os_addon_keys
}
```

</details>

<details><summary><strong>9 · Explicitly leaving addon_keys unset</strong></summary>

```hcl
module "license_no_addons" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  # addon_keys intentionally omitted — defaults to null, not an empty list
}
```

> ℹ️ Omitting `addon_keys` sends no add-on keys in the request at all, distinct from explicitly
> passing an empty list — this module does not invent a default beyond the provider's own unset
> behavior.

</details>

<details><summary><strong>10 · Omitting registration_key (failure mode, documented deliberately)</strong></summary>

```hcl
module "license_missing_key" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  # registration_key intentionally omitted
}
```

> ⚠️ This fails `terraform validate` — `registration_key` has no default and no type-level
> `optional(...)` wrapper, matching the provider's own `(Required)` designation. There is no
> "unlicensed but functional" fallback in this module by design.

</details>

<details><summary><strong>11 · Multiple devices via root-module for_each across workspaces</strong></summary>

This module manages exactly one device's license per call — fan-out across several financial-services
associations' VELOS chassis or rSeries appliances is a root-module/pipeline concern, never
handled inside a reusable module (per this module suite's authentication model).

```hcl
locals {
  devices = {
    velos_chassis_a = { registration_key = var.velos_a_registration_key }
    rseries_b       = { registration_key = var.rseries_b_registration_key }
  }
}

module "licenses" {
  source   = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"
  for_each = local.devices

  # Each for_each key corresponds to a distinct provider alias configured by the
  # wrapping root module/pipeline stage — this module itself never fans out across targets.
  registration_key = each.value.registration_key
}
```

> ⚠️ Each `for_each` iteration here still applies against whichever single `f5os` provider
> instance is in scope for that call — a per-device provider alias/workspace is a root-module
> concern, not something this module configures itself.

</details>

<details><summary><strong>12 · Referencing the id output for tracking/logging</strong></summary>

```hcl
module "license" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}

output "license_resource_id" {
  description = "Provider-internal identifier for the activated license — informational, for change-ticket/audit-trail correlation."
  value       = module.license.id
}
```

> ℹ️ Useful for correlating a Terraform apply against this device's license activation in a
> change-management record, since `id` is not consumed by any other module.

</details>

<details><summary><strong>13 · Importing an existing license activation</strong></summary>

```hcl
module "license_existing" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
}
```

```shell
terraform import module.license_existing.f5os_license.this <license-id>
```

> 🔒 After import, run `terraform plan` before any `apply` to confirm `registration_key`/`addon_keys`
> supplied here match the currently active license — a mismatch will attempt to re-activate the
> device against a different license on the next apply.

</details>

<details><summary><strong>14 · Externalizing the license server via terraform.tfvars (non-secret field only)</strong></summary>

```hcl
# license.auto.tfvars — safe to commit: license_server is not secret-shaped
license_server = "license.internal.farmcreditcasey.example"
```

```hcl
# main.tf (caller)
variable "license_server" {
  type    = string
  default = null
}

module "license_from_tfvars" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key # still sourced out of band — never in.tfvars
  license_server   = var.license_server
}
```

> ⚠️ Never place `registration_key` or `addon_keys` in a `.tfvars` file, even one excluded from
> version control on a shared machine — source them from a secret manager or CI-injected
> sensitive variable at apply time.

</details>

<details><summary><strong>🏗️ 15 · End-to-end composition</strong></summary>

License activated first against a VELOS chassis controller, then a chassis partition and a
tenant deployed once capacity is confirmed licensed — illustrating the ordering this module
typically precedes, even though no direct output/input wiring exists between them.

```hcl
module "license_chassis" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-license.git?ref=v1.0.0"

  registration_key = var.f5os_registration_key
  addon_keys       = var.f5os_addon_keys
}

module "partition_appA" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-partition.git?ref=v1.0.0"

  # Illustrative — consult terraform-f5os-partition's own README for its full variable schema.
  # No direct dependency on module.license_chassis's outputs; ordering is operational
  # (capacity must be licensed), not a Terraform graph dependency.

  depends_on = [module.license_chassis]
}

module "tenant_appA" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-tenant.git?ref=v1.0.0"

  # Illustrative — consult terraform-f5os-tenant's own README.
  # partition_name = module.partition_appA.name # VELOS only

  depends_on = [module.license_chassis, module.partition_appA]
}
```

> 💡 **Why it matters:** licensing has no natural output/input wiring to a chassis partition or
> tenant — the relationship is operational (the device must be licensed for its intended
> capacity), not a data dependency. Use an explicit `depends_on` when the ordering matters to a
> root module's apply sequence, rather than assuming Terraform infers it automatically.

</details>

---

## 📥 Inputs

| Name | Type | Required | Sensitive | Description |
|---|---|---|---|---|
| `registration_key` | `string` | Yes | Yes | Base registration key from a license server for device license activation. |
| `addon_keys` | `list(string)` | No (default `null`) | Yes | Additional registration keys from a license server. |
| `license_server` | `string` | No (default `null`) | No | The license server URL. |

<details><summary><strong>Full variable declarations</strong></summary>

```hcl
variable "registration_key" {
  type      = string
  sensitive = true
}

variable "addon_keys" {
  type      = list(string)
  default   = null
  sensitive = true
}

variable "license_server" {
  type    = string
  default = null
}
```

No default is invented for `registration_key` beyond the provider's own `(Required)` designation
— there is no "unlicensed but functional" fallback. `addon_keys` and `license_server` default to
`null`, mirroring the provider's own unset behavior rather than an invented empty-list/empty-string
default.

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | Provider-internal identifier for the `f5os_license` resource | No |
| `license_server` | The license server this activation was configured against (echoes `var.license_server`) | No |

`registration_key` and `addon_keys` are deliberately never emitted as outputs, even marked
`sensitive = true` — see "Architecture Notes."

---

## 🧠 Architecture Notes

- **Three flat top-level variables, not one wrapping object.** Unlike `terraform-f5os-vlan`'s single
 `var.vlan` object or `terraform-f5os-tenant-image`'s `var.tenant_image` object (with one field
 carved out for the sole sensitive argument), this module has two of its three arguments
 provider-marked Sensitive. Wrapping all three in one object would force `license_server`
 sensitive by association, since Terraform cannot mark a single nested attribute of an
 object-typed variable sensitive. Declaring `registration_key`, `addon_keys`, and
 `license_server` as independent top-level variables gets correct field-level redaction —
 mirroring `terraform-f5os-partition-change-password`'s precedent for a similarly small, flat,
 mostly-sensitive resource.
- **No `try(...)`/`dynamic` blocks needed.** Every argument is a flat top-level variable
 reference, not a nested object attribute — `try(...)` guards are only needed around optional
 *nested* field references, which don't exist in this module's variable design.
- **No VELOS-vs-rSeries branching.** `f5os_license` behaves identically on both platform
 contexts — there is nothing in this module's `main.tf` that varies by target; the resource
 activates whichever device the in-scope provider instance is authenticated against.
- **Device-wide scope, not partition-scoped.** A single `f5os_license` activation applies to the
 whole VELOS chassis controller or rSeries appliance — not to an individual chassis partition.
 Deactivating or changing a license affects every partition and tenant running on that device.
- **`registration_key`/`addon_keys` never emitted as outputs**, even marked sensitive — matching
 the `old_password`/`new_password` precedent in `terraform-f5os-partition-change-password`. Neither
 value should persist in any state-derived output beyond what the provider itself already
 stores in resource state.
- **No genuine child collection.** `f5os_license`'s schema is three flat arguments with no
 nested/child structure, so this module has no `for_each` inside its own boundary — it is a
 single keystone resource, full stop.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (caller must type extra) |
|---|---|---|
| Registration key | No default — always an explicit, required, `sensitive = true` input; there is no "unlicensed but functional" fallback | N/A — hard rule, not a toggle |
| Add-on keys | Defaults to `null` (no add-on keys requested), not an invented empty-list default; marked `sensitive = true` matching the provider's own designation | Caller explicitly supplies `addon_keys` for the specific entitlements required |
| License server | Defaults to `null`, leaving the provider's own default license server endpoint in effect | Caller explicitly sets `license_server` to route activation through a specific (e.g. on-premises) server |
| Secret outputs | `registration_key`/`addon_keys` are never emitted as module outputs, even marked sensitive | N/A — hard rule, not a toggle |

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newf5modules\f5os\terraform-f5os-license
terraform init -backend=false
terraform validate
terraform fmt -check
Remove-Item -Recurse -Force.terraform,.terraform.lock.hcl -ErrorAction SilentlyContinue
```

Pin every consumer to a specific release: `?ref=v1.0.0`.

---

## 🧪 Testing

This is a plan-only proof gate — it never touches a real chassis or appliance.

| Check | Catches | Does not catch |
|---|---|---|
| `terraform validate` | Missing `registration_key`, wrong type on any field, malformed HCL | Whether `registration_key`/`addon_keys` are actually valid against a real license server; RBAC/permission failures |
| `terraform fmt -check` | Formatting drift from canonical style | Anything semantic |
| `terraform plan` (human-run, against real infra) | The above gaps — a real F5OS structured error (invalid key, unreachable license server, permission denied) surfaces at plan/apply time | — |

---

## 💬 Example Output

```
$ terraform output
id = "F5OS-LIC-0001"
license_server = "license.internal.farmcreditcasey.example"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `validate` fails: `registration_key` required | Argument omitted — no default exists by design | Supply `registration_key`, sourced out of band (secret manager / `TF_VAR_*`) |
| `apply` fails with an invalid-key error | `registration_key`/`addon_keys` rejected by the license server | Confirm the keys against the license server directly; this module cannot validate key correctness at `plan` time |
| `apply` fails to reach the license server | `license_server` unreachable from the device, or F5's hosted default is unreachable from an air-gapped device | Verify network path from the device to the configured (or default) license server; set `license_server` explicitly for an on-premises server |
| Permission denied / RBAC error at `apply` | The authenticated user's role lacks license-activation privilege on the target device | Grant at least the `admin` role — license activation is not documented as available under `operator` |
| `init` cannot resolve provider version | `~> 1.10` no longer matches the current Terraform Registry listing | Re-verify the pin against the registry and update `providers.tf` |
| Plan shows unexpected diff on `license_server` with no caller change | A previous out-of-band change was made directly on the F5OS platform, or the provider's default license server endpoint changed between releases | Reconcile via `terraform import` or `terraform plan -refresh-only` before applying |

---

## 🔗 Related Docs

- [`f5os_license` resource reference](https://registry.terraform.io/providers/F5Networks/f5os/latest/docs/resources/license) — F5Networks/f5os provider docs
- [`f5os_user` resource reference](https://registry.terraform.io/providers/F5Networks/f5os/latest/docs/resources/user) — source of the confirmed RBAC role examples (`admin`, `operator`, `user`)
- Sibling/downstream domain modules: `terraform-f5os-partition`, `terraform-f5os-tenant`, `terraform-f5os-tenant-image`
- This module's [`SCOPE.md`](./SCOPE.md)

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*

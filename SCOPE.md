# SCOPE.md — terraform-f5os-license

> Lightweight SCOPE.md for a standalone module (single keystone resource, no children, no
> aggregation). Per this module suite's SCOPE.md convention, standalone modules get a lightweight
> contract carrying at minimum the two mandatory sections below.

## Design intent

Manages license activation and deactivation on an F5OS system (`f5os_license`) — a single,
device-wide operation that is independent of any tenant, VLAN, or chassis partition provisioned
on that device. Licensing gates capacity (e.g. how many tenants or how much throughput the
device is entitled to run) but does not itself configure any workload; it typically precedes
chassis-partition and tenant deployment on a freshly racked or newly provisioned VELOS chassis
controller or rSeries appliance, though the provider allows it to be applied at any time. This
module owns exactly one `f5os_license` resource per invocation.

## In scope

- `f5os_license.this` — exactly one resource per module call. No `for_each` inside this module:
  the provider's schema exposes no nested/child collection for this resource (three flat
  arguments — `registration_key`, `addon_keys`, `license_server`), so there is no genuine child
  to iterate over.

## Out of scope / consumed by id or name

- This module does not reference any sibling-owned record — it has no upstream dependency within
  the f5os catalog. Licensing is a leaf/standalone domain with no sibling family (per this module
  suite's README standard, this module's README drops the family DAG for that reason).
- No sibling module currently consumes this module's outputs by id or name — `f5os_license`'s
  `id` is a device-scoped synthetic identifier with no documented cross-reference use elsewhere
  in the F5OS provider schema, unlike `terraform-f5os-vlan`'s `vlan_id` or `terraform-f5os-tenant-image`'s
  `image_name`.

## 🔑 Required F5OS User Role / Chassis Partition Access

Least-privilege role: **`admin`**, per the `f5os_user` resource's documented role set (`role` —
"Specifies primary role assigned to the user (e.g., admin, operator, user)"). License
activation/deactivation is a device-identity-level operation, not a routine
partition/tenant-scoped operation — it is not exposed under the `operator` role in the
provider's own documentation. No F5OS RBAC role name beyond `admin`/`operator`/`user` is
asserted here, since those three are the only role values the provider's own documentation
shows as examples; the live RBAC role catalog may differ per F5OS release and should be
confirmed against the target platform's own role listing before granting access.

## F5OS Prerequisites

- F5OS provider `F5Networks/f5os` `~> 1.10` (verified current against the live Terraform
  Registry listing — v1.12.0 satisfies this constraint).
- Terraform `>= 1.12.0`.
- Applies to **both** platform contexts: a VELOS chassis controller and an rSeries appliance.
  The `f5os_license` resource's schema carries no partition-specific or appliance-specific
  argument — license activation targets the device the in-scope provider instance is
  authenticated against as a whole, not a specific chassis partition within it.
- A reachable license server (F5's hosted default, or an on-premises license server referenced
  via `license_server`) able to validate the supplied `registration_key`/`addon_keys`.
- No VLAN, chassis partition, tenant, or tenant image needs to exist before this module is
  applied — licensing has no dependency on any other F5OS object in this catalog. It instead
  typically precedes `terraform-f5os-partition` (VELOS) and `terraform-f5os-tenant` deployment, since
  unlicensed capacity may not support the intended partition/tenant footprint.
- The single, already-authenticated `f5os` provider instance in scope must target the chassis
  controller or appliance whose license this module activates/deactivates.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Provider-internal identifier for the `f5os_license` resource | Not consumed by any sibling module — informational/import use |
| `license_server` | The license server this activation was configured against (echoes input) | Not consumed by any sibling module — informational only |

## Provider gotchas

- **`registration_key` and `addon_keys` are both provider-marked Sensitive.** This module
  declares them as their own dedicated `sensitive = true` top-level variables rather than fields
  inside a single wrapping object, since Terraform cannot mark a single nested attribute of an
  object-typed variable sensitive — mirroring `terraform-f5os-partition-change-password`'s precedent
  for a small, flat, mostly-sensitive resource. Never source either as a literal default;
  provision out of band.
- **No closed enum in this schema.** Unlike `terraform-f5os-tenant-image`'s `protocol` argument,
  `f5os_license` has no field the type system cannot otherwise express, so this module carries
  no `validation {}` block.
- **Device-wide scope, not partition-scoped.** A single `f5os_license` activation applies to the
  whole VELOS chassis controller or rSeries appliance the provider instance targets — it is not
  scoped to an individual chassis partition. Deactivating or changing a license affects every
  partition and tenant running on that device.
- **Fetched schema surfaces no `(Requires replacement)` annotation** on any argument, but
  changing `registration_key` in practice re-activates the device against a different license —
  verify actual in-place-update behavior against a real `terraform plan` before assuming it is
  a routine, low-impact change on a production device.

## Design decisions

- **Standalone, not aggregation or composite.** `f5os_license`'s schema exposes no nested/child
  collection — every argument is a flat string or list-of-string. There is no natural
  `for_each`-able child inside this module's own boundary.
- **Three flat top-level variables, not a single wrapping object.** Because 2 of the 3 arguments
  (`registration_key`, `addon_keys`) are provider-marked Sensitive and the third
  (`license_server`) is not secret-shaped, wrapping all three in one object variable would force
  `license_server` sensitive by association. This deviates from the single wrapping-object
  pattern used by `terraform-f5os-vlan`/`terraform-f5os-tenant-image` (where the sensitive field is the
  minority), instead mirroring `terraform-f5os-partition-change-password`'s fully-flat approach for
  a small, mostly-sensitive resource — see `variables.tf`'s inline notes.
- **No secrets baked into any default.** `registration_key` has no default (required); `addon_keys`
  defaults to `null`, not an empty list; `license_server` defaults to `null`, leaving the
  provider's own default license server endpoint in effect.
- **`registration_key`/`addon_keys` never emitted as outputs**, even marked sensitive — matching
  the `old_password`/`new_password` precedent in `terraform-f5os-partition-change-password`. Neither
  value should persist in any state-derived output beyond what the provider itself already
  stores in resource state.

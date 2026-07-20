# 🔵 F5OS **NTP Server** Terraform Module

> Manages a single NTP server entry (`f5os_ntp_server`) on an F5OS platform — VELOS chassis partition or rSeries appliance — targeting the `F5Networks/f5os` provider `~> 1.10` (verified against v1.12.0).

![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.12.0-7B42BC?style=flat-square)
![Provider](https://img.shields.io/badge/f5os-~%3E1.10-E4002B?style=flat-square)
![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB?style=flat-square)
![Type](https://img.shields.io/badge/type-standalone-8957E5?style=flat-square)
![Resources](https://img.shields.io/badge/resources-1-2E7D32?style=flat-square)
![Posture](https://img.shields.io/badge/posture-plan--only-1B2A4A?style=flat-square)

---

## 🧩 Overview

- 🏷️ Manages exactly one `f5os_ntp_server` resource — a required server address plus five optional arguments (`iburst`, `key_id`, `ntp_authentication`, `ntp_service`, `prefer`).
- 🧱 Standalone module: single keystone resource named `this`, no children, no `for_each` inside the module boundary.
- 🌐 Applies identically to a VELOS chassis partition or an rSeries appliance — the `f5os_ntp_server` schema carries no platform-specific argument.
- ⏱️ Sits in the `dns-naming-time` domain alongside `terraform-f5os-dns` — both are leaf, system-configuration modules with no cross-reference to one another.
- 🚫 No secrets, no nested blocks, no universal tail (`tags`/`timeouts`) — `key_id` is a numeric reference to a pre-existing authentication key, not a credential itself.

> 💡 **Why it matters:** accurate time synchronization underpins certificate validation, log correlation, and authentication protocols across the whole F5OS platform — a drifting clock on a VELOS chassis partition or rSeries appliance can produce confusing, hard-to-diagnose failures elsewhere in the stack. Configuring NTP explicitly, per server, keeps this dependency visible and reviewable rather than left to an undocumented platform default.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
graph LR
 NTP["terraform-f5os-ntp-server"]:::this
 DNS["terraform-f5os-dns"]:::sibling
 SYSTEM["terraform-f5os-system"]:::sibling
 PLATFORM["F5OS platform (VELOS chassis partition or rSeries appliance)"]:::target

 NTP -->|"created directly against"| PLATFORM
 DNS -->|"created directly against"| PLATFORM
 SYSTEM -->|"created directly against"| PLATFORM
 NTP -.->|"sibling in dns-naming-time domain"| DNS

 classDef this fill:#E4002B,color:#ffffff,stroke:#8f0016,stroke-width:1px;
 classDef target fill:#1B2A4A,color:#ffffff,stroke:#0d1626,stroke-width:1px;
 classDef sibling fill:#E8E8E8,color:#1a1a1a,stroke:#b5b5b5,stroke-width:1px;
```

`terraform-f5os-ntp-server` (red) is a leaf module in the `dns-naming-time` domain — it has no
upstream dependency on another `terraform-f5os-*` module's output, and no documented sibling module
currently consumes its outputs either. `terraform-f5os-dns` is shown as its named sibling in the same
domain (both configure basic system network-services settings directly against the platform);
`terraform-f5os-system` is shown for the same reason it appears in this module suite's domain map
(system/identity), not because this module references it. The dotted edge to `terraform-f5os-dns`
denotes domain membership only — it is not a Terraform data dependency.

---

## 🧬 What this builds

```mermaid
graph LR
 subgraph Inputs["Inputs"]
 VAR["var.ntp_server { server, iburst, key_id, ntp_authentication, ntp_service, prefer }"]
 end

 RES["f5os_ntp_server.this"]:::this

 subgraph Outputs["Outputs"]
 OUT_ID["id"]
 OUT_SERVER["server"]
 end

 VAR -->|"server, iburst, key_id, ntp_authentication, ntp_service, prefer"| RES
 RES -->|"exposes"| OUT_ID
 RES -->|"exposes"| OUT_SERVER

 classDef this fill:#E4002B,color:#ffffff,stroke:#8f0016,stroke-width:1px;
```

**Resource inventory**

| Resource | Terraform address | Cardinality |
|---|---|---|
| `f5os_ntp_server` | `f5os_ntp_server.this` | Exactly 1 per module call |

---

## ✅ Provider / Versions

| Item | Value |
|---|---|
| Terraform floor | `>= 1.12.0` |
| Provider pin | `F5Networks/f5os` `~> 1.10` — verified against the live Terraform Registry listing; `terraform init` resolved v1.12.0 during authoring, which satisfies this constraint |
| Provider block | None in this module — the caller configures `provider "f5os" {}` once, in the root module, targeting a single already-authenticated VELOS chassis controller or rSeries appliance |
| Platform context | **Both** — VELOS chassis partition and rSeries appliance. `f5os_ntp_server`'s schema carries no partition-specific or appliance-specific argument; behavior is identical on either target |

**Schema notes that bite** (verified against the live `f5os_ntp_server` Argument Reference):

- `id` is documented as *"Terraform synthetic ID (server address)"* — it is not a separate
 provider-internal object identifier, it **is** the `server` value. Both are still emitted as
 distinct outputs per house style, but do not expect `id` to carry information `server` does not
 already show.
- `iburst`, `ntp_authentication`, `ntp_service`, and `prefer` are documented as **Optional**
 booleans with no stated default value. Terraform's type system cannot surface what the provider
 or the underlying F5OS platform actually does when one is omitted — this module does not invent
 a default, it passes `null` through and defers to the provider/platform's own behavior. Confirm
 actual behavior against a real `terraform plan`/`apply` before assuming a specific outcome.
- `key_id` "should be configured with a key ID that has been already created on the system," per
 the provider's own documentation. This module does not create, validate, or manage NTP
 authentication keys — a `key_id` that does not exist on the target platform will pass
 `terraform validate` and fail only at `apply` time.
- The fetched Argument Reference does not surface an explicit `(Requires replacement)` annotation
 on `server`, but since it is this resource's identifying value (and literally its synthetic
 `id`), treat changing it as equivalent to replacing the NTP server entry in practice — confirm
 against a real `terraform plan` before assuming safe in-place update.
- Import uses the bare server address as the resource ID
 (`terraform import f5os_ntp_server.example 10.20.30.40`), not a composite string.

---

## 🔑 Required F5OS User Role / Chassis Partition Access

Least-privilege role: **`operator`**, per the `f5os_user` resource's documented role set
(`role` — *"Specifies primary role assigned to the user (e.g., admin, operator, user)"*), scoped
to system network-services privilege. NTP server management privilege scoped to the target
chassis partition (VELOS) or the appliance itself (rSeries) is sufficient for routine NTP server
create/read/update/delete; `admin` is not required. No role name beyond `operator` / `admin` /
`user` is asserted here — those are the only values the provider's own documentation shows as
examples. Confirm the live RBAC role catalog on the target platform before granting access, since
it may differ per F5OS release.

## F5OS Prerequisites

- F5OS provider `F5Networks/f5os` `~> 1.10`; Terraform `>= 1.12.0`.
- Applies to **both** platform contexts — no partition or appliance-specific prerequisite exists
 for `f5os_ntp_server` itself.
- If `ntp_authentication = true` with a `key_id` set, the referenced NTP authentication key must
 already be configured on the target F5OS system — no module in the current `terraform-f5os-*`
 catalog owns NTP authentication key lifecycle, so this key is provisioned out of band.
- No image, chassis partition, or tenant needs to be staged before this module — an NTP server has
 no dependency on any other F5OS object in this catalog.
- The single, already-authenticated `f5os` provider instance in scope must target the chassis
 partition or appliance where the NTP server should be visible.

---

## 📁 Module Structure

```
terraform-f5os-ntp-server/
├── providers.tf # required_version, F5Networks/f5os ~> 1.10 — no provider {} block
├── variables.tf # var.ntp_server { server, iburst, key_id, ntp_authentication, ntp_service, prefer }
├── main.tf # f5os_ntp_server.this — the module's single keystone resource
├── outputs.tf # id, server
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

module "ntp_primary" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.40"
    ntp_service = true
  }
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
| `id` | Terraform synthetic identifier for the `f5os_ntp_server` resource — the configured NTP server address itself, per the provider's own documented ID scheme | Informational / import use — not typically referenced by sibling modules |
| `server` | The IPv4/IPv6 address or FQDN of the NTP server configured on the platform | Not currently referenced by a documented sibling-module argument; available for root-module composition |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal NTP server</strong></summary>

The smallest real call — just the required `server` address, with the NTP service explicitly
enabled.

```hcl
module "ntp_minimal" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.40"
    ntp_service = true
  }
}
```

> 💡 `ntp_service` has no documented provider default — set it explicitly rather than relying on
> unstated platform behavior.

</details>

<details><summary><strong>2 · Iburst enabled for faster synchronization</strong></summary>

```hcl
module "ntp_iburst" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.41"
    ntp_service = true
    iburst      = true
  }
}
```

> ℹ️ `iburst` speeds up initial clock synchronization by sending a burst of packets on startup —
> useful for servers with an unreliable initial link to the NTP source.

</details>

<details><summary><strong>3 · Preferred NTP server</strong></summary>

```hcl
module "ntp_preferred" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.42"
    ntp_service = true
    prefer      = true
  }
}
```

> 💡 Set `prefer = true` on the single most reliable/lowest-latency server when configuring
> multiple NTP servers (see Example 7) — the platform biases synchronization toward this source.

</details>

<details><summary><strong>4 · NTP authentication with a pre-existing key</strong></summary>

```hcl
module "ntp_authenticated" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server             = "10.20.30.43"
    ntp_service        = true
    ntp_authentication = true
    key_id             = 123
  }
}
```

> ⚠️ `key_id` must reference an authentication key that **already exists** on the target F5OS
> system — this module does not create or manage NTP authentication keys. A nonexistent `key_id`
> passes `terraform validate` and fails only at `apply` time.

</details>

<details><summary><strong>5 · NTP service explicitly disabled</strong></summary>

```hcl
module "ntp_service_disabled" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.44"
    ntp_service = false
  }
}
```

> ℹ️ The server entry itself is still configured/retained; only the NTP service flag is set to
> `false`. Confirm against the target platform whether this fully suppresses synchronization or
> only this entry's participation — the provider's documentation does not specify the precise
> runtime effect.

</details>

<details><summary><strong>6 · Omitting all optional arguments (documented deferral)</strong></summary>

```hcl
module "ntp_defaults_deferred" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server = "10.20.30.45"
    # iburst, key_id, ntp_authentication, ntp_service, prefer intentionally omitted
  }
}
```

> ⚠️ This passes `terraform validate` (every omitted field is `optional(...)` with no forced
> default in this module), but the provider documents no explicit default for any of these five
> booleans/number either — behavior is deferred entirely to the provider/platform. Verify actual
> behavior against a real `terraform plan`/`apply` rather than assuming a specific outcome.

</details>

<details><summary><strong>7 · Multiple NTP servers via root-module for_each</strong></summary>

This module manages exactly one NTP server per call — fan-out across several servers is a
root-module concern.

```hcl
locals {
  ntp_servers = {
    primary   = { server = "10.20.30.40", ntp_service = true, prefer = true }
    secondary = { server = "10.20.30.41", ntp_service = true, iburst = true }
  }
}

module "ntp_servers" {
  source   = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"
  for_each = local.ntp_servers

  ntp_server = each.value
}
```

</details>

<details><summary><strong>8 · VELOS chassis partition target context</strong></summary>

The module call itself is identical to the rSeries case — only the caller's `provider "f5os" {}`
block (outside this module) changes to point at the VELOS chassis controller partition's
management endpoint.

```hcl
# provider "f5os" {
# host = var.velos_partition_mgmt_ip
# username = var.f5os_username
# password = var.f5os_password
# }

module "ntp_velos" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.50"
    ntp_service = true
  }
}
```

</details>

<details><summary><strong>9 · rSeries appliance target context</strong></summary>

```hcl
# provider "f5os" {
# host = var.rseries_appliance_mgmt_ip
# username = var.f5os_username
# password = var.f5os_password
# }

module "ntp_rseries" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.51"
    ntp_service = true
  }
}
```

> 💡 `f5os_ntp_server` behaves identically on VELOS and rSeries — there is no platform-context
> branch inside this module.

</details>

<details><summary><strong>10 · Externalizing input via terraform.tfvars</strong></summary>

```hcl
# ntp_server.auto.tfvars
ntp_server = {
  server      = "10.20.30.52"
  ntp_service = true
  iburst      = true
}
```

```hcl
# main.tf (caller)
module "ntp_from_tfvars" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = var.ntp_server
}
```

</details>

<details><summary><strong>11 · FQDN NTP server</strong></summary>

`server` accepts an FQDN as well as an IPv4/IPv6 address.

```hcl
module "ntp_fqdn" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "pool.ntp.org"
    ntp_service = true
  }
}
```

> ℹ️ Confirm the target chassis partition/appliance's management network can actually resolve and
> reach the FQDN before relying on it in production — this module does not validate reachability.

</details>

<details><summary><strong>12 · Importing an existing NTP server</strong></summary>

```hcl
module "ntp_existing" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.40"
    ntp_service = true
  }
}
```

```shell
terraform import module.ntp_existing.f5os_ntp_server.this 10.20.30.40
```

> 🔒 Per the provider's documented import syntax, the bare server address is the import key — not
> a composite string.

</details>

<details><summary><strong>13 · Referencing the configured server address in root-module outputs</strong></summary>

No sibling module in the current catalog consumes this module's `server` output directly, but a
root module may still want to surface it — e.g. for a monitoring/inventory record.

```hcl
module "ntp_primary" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.40"
    ntp_service = true
    prefer      = true
  }
}

output "primary_ntp_server" {
  description = "The NTP server address configured as the preferred time source."
  value       = module.ntp_primary.server
}
```

</details>

<details><summary><strong>🏗️ 14 · End-to-end composition</strong></summary>

NTP and DNS — the two leaf modules in the `dns-naming-time` domain — provisioned together against
the same VELOS chassis partition as part of a device baseline, illustrating that neither depends
on the other but both are commonly configured in the same root-module pass.

```hcl
# provider "f5os" {
# host = var.velos_partition_mgmt_ip
# username = var.f5os_username
# password = var.f5os_password
# }

module "ntp_primary" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.40"
    ntp_service = true
    prefer      = true
    iburst      = true
  }
}

module "ntp_secondary" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-ntp-server.git?ref=v1.0.0"

  ntp_server = {
    server      = "10.20.30.41"
    ntp_service = true
    iburst      = true
  }
}

module "dns_baseline" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-dns.git?ref=v1.0.0"

  # Illustrative — consult terraform-f5os-dns's own README for its full variable schema.
}
```

> 💡 **Why it matters:** NTP and DNS are both baseline, platform-level settings that a device
> baseline root module typically configures once per chassis partition or appliance, independently
> of any tenant workload deployed later. Neither module references the other's output — they are
> composed side by side, not chained.

</details>

---

## 📥 Inputs

| Name | Type | Required | Description |
|---|---|---|---|
| `ntp_server` | `object({ server = string, iburst = optional(bool), key_id = optional(number), ntp_authentication = optional(bool), ntp_service = optional(bool), prefer = optional(bool) })` | Yes | NTP server configuration, 1:1 mapped to the `f5os_ntp_server` provider schema. |

<details><summary><strong>Full <code>ntp_server</code> object schema</strong></summary>

```hcl
variable "ntp_server" {
  type = object({
    server             = string           # Required. IPv4/IPv6 address or FQDN.
    iburst             = optional(bool)   # Optional. No documented provider default.
    key_id             = optional(number) # Optional. Must reference a key already on the system.
    ntp_authentication = optional(bool)   # Optional. No documented provider default.
    ntp_service        = optional(bool)   # Optional. No documented provider default.
    prefer             = optional(bool)   # Optional. No documented provider default.
  })
}
```

No default is invented for any optional field beyond the provider's own `null`/unset behavior —
passing them unset mirrors the provider's schema exactly rather than papering over the fact that
the fetched documentation states no explicit default for any of the five optional arguments.

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | Terraform synthetic identifier for the `f5os_ntp_server` resource — in practice the same value as `server` | No |
| `server` | The IPv4/IPv6 address or FQDN of the NTP server configured on the platform — the value to reference for cross-referencing this NTP server elsewhere | No |

---

## 🧠 Architecture Notes

- **Single keystone resource, no `for_each`.** `f5os_ntp_server`'s schema exposes no nested/child
 collection (`server` plus five optional flags/numbers), so this module has no genuine child to
 iterate over. Multiplicity (many NTP servers) is a root-module concern — see Example 7.
- **`try(x, null)` on every optional field in `main.tf`.** Defensive around all five optional
 arguments this module's object wraps; functionally equivalent to referencing the field directly
 given `optional(...)`'s own null-default behavior, but kept explicit per house style for optional
 nested-field references.
- **No VELOS-vs-rSeries branching.** `f5os_ntp_server` behaves identically on both platform
 contexts — there is nothing in this module's `main.tf` that varies by target.
- **No default invented for `iburst`/`ntp_authentication`/`ntp_service`/`prefer`.** The fetched
 provider schema documents these as Optional booleans with no stated default; rather than guess
 at (and potentially misrepresent) the provider's or platform's actual behavior, this module
 passes `null` through unless the caller sets a value explicitly.
- **`key_id` is a reference, not an owned object.** This catalog currently has no module that
 creates or manages NTP authentication keys — `key_id` must point at a key already present on the
 target system, provisioned out of band.
- **`id` and `server` carry the same value.** The provider documents the resource's `id` as the
 server address itself; both are emitted (id first, per house style) but do not expect additional
 information from `id` beyond what `server` already shows.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (caller must type extra) |
|---|---|---|
| NTP server address | No default `server` — always an explicit, required input; matches the house-wide rule against implicit "safe" defaults for network-facing configuration | N/A — hard rule, not a toggle |
| NTP service / authentication enablement | This module does not silently force `ntp_service` or `ntp_authentication` to any particular value — the provider documents no default for either, so this module passes the caller's input straight through rather than assuming an enabled or disabled posture on the caller's behalf | Caller explicitly sets `ntp_service`/`ntp_authentication` per their compliance/operational requirements |
| NTP authentication key | Not created or assumed by this module — `key_id` must reference a key the caller has already provisioned on the target system out of band | Caller supplies a valid, pre-existing `key_id` when `ntp_authentication = true` |
| Credentials / secrets | Not applicable — `f5os_ntp_server` carries no secret-shaped argument; `key_id` is a numeric reference, not a credential value | N/A |

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newf5modules\f5os\terraform-f5os-ntp-server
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
| `terraform validate` | Missing `server`, wrong type on any field, malformed HCL | The undocumented-default behavior of `iburst`/`ntp_authentication`/`ntp_service`/`prefer`; a `key_id` that does not exist on the target system; RBAC/permission failures |
| `terraform fmt -check` | Formatting drift from canonical style | Anything semantic |
| `terraform plan` (human-run, against real infra) | The above two gaps — a real F5OS structured error surfaces at plan/apply time | — |

---

## 💬 Example Output

```
$ terraform output
id = "10.20.30.40"
server = "10.20.30.40"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with a key-not-found error | `key_id` references an NTP authentication key that does not exist on the target platform | Provision the key out of band before setting `ntp_authentication = true` with that `key_id` (see Example 4) |
| `apply` succeeds but time does not appear to synchronize | `ntp_service` left unset/omitted and the platform's own default is disabled (unconfirmed — the provider documents no explicit default) | Set `ntp_service = true` explicitly (see Example 1) |
| Permission denied / RBAC error at `apply` | The authenticated user's role lacks NTP/network-services management privilege on the target chassis partition or appliance | Grant at least the `operator` role scoped to that partition/appliance |
| `init` cannot resolve provider version | `~> 1.10` no longer matches the current Terraform Registry listing | Re-verify the pin against the registry and update `providers.tf` |
| Plan shows unexpected diff on `server` with no caller change | A previous out-of-band change was made directly on the F5OS platform | Reconcile via `terraform import` or `terraform plan -refresh-only` before applying |

---

## 🔗 Related Docs

- [`f5os_ntp_server` resource reference](https://registry.terraform.io/providers/F5Networks/f5os/latest/docs/resources/ntp_server) — F5Networks/f5os provider docs
- [`f5os_user` resource reference](https://registry.terraform.io/providers/F5Networks/f5os/latest/docs/resources/user) — source of the confirmed RBAC role examples (`admin`, `operator`, `user`)
- Sibling module: `terraform-f5os-dns` (same `dns-naming-time` domain)
- This module's [`SCOPE.md`](./SCOPE.md)

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*

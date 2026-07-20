# SCOPE.md — terraform-f5os-ntp-server

> Lightweight SCOPE.md for a standalone module (single keystone resource, no children, no
> aggregation). Per this module suite's SCOPE.md convention, standalone modules get a lightweight
> contract carrying at minimum the two mandatory sections below.

## Design intent

Manages a single NTP server entry (`f5os_ntp_server`) on an F5OS-based system. NTP configuration
is the same object on both platform contexts F5OS supports — a VELOS chassis partition or an
rSeries appliance — the provider does not branch this resource's behavior by platform. This
module owns exactly one `f5os_ntp_server` resource per invocation; it does not own or reference
DNS, system, or authentication settings. Callers needing multiple NTP servers invoke this module
multiple times (root-module `for_each`), consistent with Casey's rule that fan-out across multiple
targets is a root-module/pipeline concern, not something this module does internally.

## In scope

- `f5os_ntp_server.this` — exactly one resource per module call. No `for_each` inside this module:
  the provider's schema exposes no nested/child collection for this resource (`server`, `iburst`,
  `key_id`, `ntp_authentication`, `ntp_service`, `prefer`, plus a computed `id`), so there is no
  genuine child to iterate over.

## Out of scope / consumed by id or name

- This module does not reference any sibling-owned record — it has no upstream dependency within
  the f5os catalog. `key_id` is a **numeric reference to an NTP authentication key that must
  already exist on the F5OS system** — per the provider's own documentation, this module does not
  create or manage that key; no module in the current `terraform-f5os-*` catalog owns NTP
  authentication key lifecycle, so this key must be provisioned out of band (directly on the
  platform, or via a future module if the provider's schema grows a dedicated key resource).
- This module is not consumed by any other module's outputs in the current catalog — it has no
  documented downstream reference. It is a leaf, system-configuration module analogous to
  `terraform-f5os-dns` in the same `dns-naming-time` domain.

## 🔑 Required F5OS User Role / Chassis Partition Access

Least-privilege role: **`operator`**, per the `f5os_user` resource's documented role set
(`role` — "Specifies primary role assigned to the user (e.g., admin, operator, user)"), scoped to
system network-services privilege. NTP server management privilege scoped to the target chassis
partition (VELOS) or the appliance itself (rSeries) is sufficient for routine NTP server
create/read/update/delete; the `admin` role is not required. No F5OS RBAC role name beyond
`operator`/`admin`/`user` is asserted here, since those three are the only role values the
provider's own documentation shows as examples — the live RBAC role catalog may differ per F5OS
release and should be confirmed against the target platform's own role listing before granting
access.

## F5OS Prerequisites

- F5OS provider `F5Networks/f5os` `~> 1.10` (verified current against the live Terraform Registry
  listing — v1.12.0 satisfies this constraint).
- Terraform `>= 1.12.0`.
- Applies to **both** platform contexts: a VELOS chassis partition and an rSeries appliance. The
  `f5os_ntp_server` resource's schema carries no partition-specific or appliance-specific
  argument, so this module does not assume or require one platform over the other.
- If `ntp_authentication = true` and `key_id` is set, the referenced NTP authentication key must
  already be configured on the target F5OS system — this module does not create it.
- No image, partition, or tenant must be staged before this module — an NTP server has no
  dependency on any other F5OS object in this catalog.
- The single, already-authenticated `f5os` provider instance in scope must target the chassis
  partition or appliance where the NTP server should be visible — this module never configures or
  fans out across multiple targets itself.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform synthetic identifier for the `f5os_ntp_server` resource (the server address, per the provider's own documented ID scheme) | Not typically referenced by sibling modules — informational/import use |
| `server` | The IPv4/IPv6 address or FQDN of the NTP server actually configured on the platform | Not currently referenced by a documented sibling-module argument; available for root-module composition |

## Provider gotchas

- `id` and `server` carry the same value in practice — the provider's own documentation states the
  resource's `id` **is** the server address ("Terraform synthetic ID (server address)"), not a
  separate provider-internal object identifier. Both are still emitted as distinct outputs per
  house style (id first, then the identifying attribute), but callers should not expect `id` to
  reveal anything `server` does not already show.
- `iburst`, `ntp_authentication`, `ntp_service`, and `prefer` have no default documented in the
  fetched provider schema — this module does not invent one. Leaving any of these unset passes
  `terraform validate` and defers to whatever the provider/platform itself does with an absent
  argument; confirm actual behavior against a real `terraform plan`/`apply` before assuming a
  specific default.
- `key_id` "should be configured with a key ID that has been already created on the system," per
  the provider's own Argument Reference — this module does not validate that the referenced key
  exists; a mismatched `key_id` will pass `terraform validate` and fail only at `apply` time
  against a real chassis/appliance.
- Changing `server` on an existing `f5os_ntp_server.this` resource changes the resource's
  identifying value (its synthetic `id`); treat it as effectively equivalent to replacing the NTP
  server entry in practice, even though the fetched schema does not carry an explicit
  `(Requires replacement)` annotation — verify against a real `terraform plan` before assuming
  in-place update behavior on a real target.
- Managing multiple NTP servers is a root-module concern (see README Example 6) — this module
  manages exactly one `server` per invocation.

## Design decisions

- **Standalone, not aggregation or composite.** `f5os_ntp_server`'s schema exposes no nested/child
  collection — it is five flat arguments (`server`, `iburst`, `key_id`, `ntp_authentication`,
  `ntp_service`, `prefer`) plus a computed `id`. There is no natural `for_each`-able child inside
  this module's own boundary.
- **Single object variable (`ntp_server`)**, not six flat top-level variables. Wrapping all six
  arguments in one `object({...})` keeps the module's contract self-describing (the type carries
  the schema) while still mapping 1:1 to the provider's real argument names — no renaming, no
  invented nesting beyond the one wrapping level.
- **No `validation {}` blocks.** Per this module suite's design conventions, `validation {}` is
  reserved for closed enums the type system cannot express; none of this resource's arguments are
  closed enums — `server` is a free-form string, the rest are booleans/a number — so nothing here
  qualifies.
- **No `sensitive = true` fields.** `key_id` is a numeric reference to a pre-existing key on the
  system, not a secret value itself; no argument on `f5os_ntp_server` is secret-shaped.

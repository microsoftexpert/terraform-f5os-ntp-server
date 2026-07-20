variable "ntp_server" {
 description = <<-EOT
 NTP server configuration for a single f5os_ntp_server resource, mapped 1:1 to the
 F5Networks/f5os provider's real argument structure. Applies identically to a VELOS
 chassis partition or an rSeries appliance target — f5os_ntp_server carries no
 platform-specific argument.

 server - (Required) IPv4/IPv6 address or FQDN of the NTP server.

 iburst - (Optional) Enable iburst for faster synchronization. The
 provider documents no explicit default for this argument;
 left unset (null) unless the caller supplies it explicitly,
 rather than this module inventing one.

 key_id - (Optional) Key ID used for authentication with this NTP
 server. Per the provider's own documentation, this must
 already be configured as a key ID that exists on the system —
 this module only references the key by number, it does not
 create or manage NTP authentication keys itself.

 ntp_authentication - (Optional) Enable or disable NTP authentication for this
 server. No default documented by the provider; this module
 does not silently force a value — see the README's
 "🧱 Design Principles" table.

 ntp_service - (Optional) Enable or disable the NTP service itself. No
 default documented by the provider; left to the caller
 rather than assumed by this module.

 prefer - (Optional) Set to true if this is the preferred NTP server.

 No default NTP server address is assumed by this module — server is always a
 required, explicit input, matching our secure-by-default posture for F5OS
 modules (no implicit "safe" NTP source is invented on the caller's behalf).
 EOT
 type = object({
 server = string
 iburst = optional(bool)
 key_id = optional(number)
 ntp_authentication = optional(bool)
 ntp_service = optional(bool)
 prefer = optional(bool)
 })
}

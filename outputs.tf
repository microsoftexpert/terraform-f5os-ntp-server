output "id" {
 description = "Terraform synthetic identifier for the f5os_ntp_server resource. Per the provider's own documentation this is the configured NTP server address itself, not a separate provider-internal object ID — in practice it is the same value as the server output below."
 value = f5os_ntp_server.this.id
}

output "server" {
 description = "The IPv4/IPv6 address or FQDN of the NTP server configured on the F5OS platform — the value sibling modules or root-module composition should reference when cross-referencing this NTP server elsewhere, rather than a hardcoded literal."
 value = f5os_ntp_server.this.server
}

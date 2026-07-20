# terraform-f5os-ntp-server — thin, total renderer for a single f5os_ntp_server
# resource.
#
# Standalone module: one keystone resource named "this", no children, no
# for_each. Applies identically whether the in-scope provider instance is
# authenticated against a VELOS chassis partition or an rSeries appliance —
# f5os_ntp_server does not branch on platform context. Managing multiple NTP
# servers is a root-module concern (invoke this module once per server via a
# keyed for_each in the calling root module), consistent with terraform-f5os-vlan.

resource "f5os_ntp_server" "this" {
 server = var.ntp_server.server
 iburst = try(var.ntp_server.iburst, null)
 key_id = try(var.ntp_server.key_id, null)
 ntp_authentication = try(var.ntp_server.ntp_authentication, null)
 ntp_service = try(var.ntp_server.ntp_service, null)
 prefer = try(var.ntp_server.prefer, null)
}

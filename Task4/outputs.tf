output "network_id" {
  description = "ID of the pilot VPC."
  value       = yandex_vpc_network.analytics.id
}

output "subnet_id" {
  description = "ID of the private subnet."
  value       = yandex_vpc_subnet.private.id
}

output "nat_gateway_id" {
  description = "ID of the outbound NAT gateway."
  value       = yandex_vpc_gateway.egress.id
}

output "vm_id" {
  description = "ID of the analytics pilot VM."
  value       = yandex_compute_instance.analytics.id
}

output "vm_private_ip" {
  description = "Private IPv4 address of the pilot VM; no public IPv4 is allocated."
  value       = yandex_compute_instance.analytics.network_interface[0].ip_address
}

output "data_disk_id" {
  description = "ID of the attached empty data disk."
  value       = yandex_compute_disk.data.id
}

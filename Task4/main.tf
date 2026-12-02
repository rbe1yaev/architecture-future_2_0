terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.255.0"
    }
  }
}

# Credentials are provided outside the repository via YC_TOKEN or
# YC_SERVICE_ACCOUNT_KEY_FILE. Never place them in terraform.tfvars.
provider "yandex" {
  folder_id = var.folder_id
  zone      = var.zone
}

data "yandex_compute_image" "ubuntu" {
  family = var.image_family
}

resource "yandex_vpc_network" "analytics" {
  name = "${var.name_prefix}-network"
}

resource "yandex_vpc_gateway" "egress" {
  name = "${var.name_prefix}-nat"

  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private" {
  name       = "${var.name_prefix}-routes"
  network_id = yandex_vpc_network.analytics.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.egress.id
  }
}

resource "yandex_vpc_subnet" "private" {
  name           = "${var.name_prefix}-private"
  zone           = var.zone
  network_id     = yandex_vpc_network.analytics.id
  v4_cidr_blocks = [var.subnet_cidr]
  route_table_id = yandex_vpc_route_table.private.id
}

resource "yandex_vpc_security_group" "analytics" {
  name        = "${var.name_prefix}-sg"
  description = "Pilot analytics VM: no inbound access, HTTPS and DNS outbound only"
  network_id  = yandex_vpc_network.analytics.id

  egress {
    description    = "HTTPS updates and package downloads"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "DNS over UDP"
    protocol       = "UDP"
    port           = 53
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "DNS over TCP"
    protocol       = "TCP"
    port           = 53
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_disk" "data" {
  name = "${var.name_prefix}-data"
  type = "network-ssd"
  zone = var.zone
  size = var.data_disk_size_gb
}

resource "yandex_compute_instance" "analytics" {
  name        = "${var.name_prefix}-vm"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = var.vm_cores
    memory = var.vm_memory_gb
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-hdd"
      size     = var.boot_disk_size_gb
    }
  }

  secondary_disk {
    disk_id     = yandex_compute_disk.data.id
    auto_delete = false
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.analytics.id]
  }
}

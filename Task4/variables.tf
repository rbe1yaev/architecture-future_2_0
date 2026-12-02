variable "folder_id" {
  description = "Existing Yandex Cloud folder ID; replace the placeholder in terraform.tfvars."
  type        = string

  validation {
    condition     = length(trimspace(var.folder_id)) > 0 && var.folder_id != "REPLACE_WITH_FOLDER_ID"
    error_message = "Set folder_id to an existing Yandex Cloud folder ID before planning."
  }
}

variable "zone" {
  description = "Availability zone for the single-zone pilot."
  type        = string
  default     = "ru-central1-a"
}

variable "name_prefix" {
  description = "Prefix for resources belonging to the analytics pilot."
  type        = string
  default     = "future-analytics-pilot"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,35}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3–37 lowercase Latin letters, digits or hyphens; begin with a letter and end with a letter or digit."
  }
}

variable "subnet_cidr" {
  description = "Private IPv4 block; must not overlap other subnets in this VPC."
  type        = string
  default     = "10.42.10.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 1))
    error_message = "subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "image_family" {
  description = "Public Ubuntu image family in Yandex Cloud standard-images."
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "vm_cores" {
  description = "vCPU count for the pilot VM."
  type        = number
  default     = 2

  validation {
    condition     = var.vm_cores >= 2 && var.vm_cores % 2 == 0
    error_message = "vm_cores must be an even number of at least 2 for this VM platform."
  }
}

variable "vm_memory_gb" {
  description = "RAM in GB for the pilot VM."
  type        = number
  default     = 4

  validation {
    condition     = var.vm_memory_gb >= 2
    error_message = "vm_memory_gb must be at least 2 GB."
  }
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB, at least the selected image minimum."
  type        = number
  default     = 20

  validation {
    condition     = var.boot_disk_size_gb >= 20
    error_message = "boot_disk_size_gb must be at least 20 GB for the selected pilot image."
  }
}

variable "data_disk_size_gb" {
  description = "Empty secondary network-ssd disk size in GB."
  type        = number
  default     = 10

  validation {
    condition     = var.data_disk_size_gb >= 10
    error_message = "data_disk_size_gb must be at least 10 GB."
  }
}

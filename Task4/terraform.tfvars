# Replace with the ID of an existing Yandex Cloud folder before terraform plan.
# Credentials belong in YC_TOKEN or YC_SERVICE_ACCOUNT_KEY_FILE, not here.
folder_id = "REPLACE_WITH_FOLDER_ID"

zone              = "ru-central1-a"
name_prefix       = "future-analytics-pilot"
subnet_cidr       = "10.42.10.0/24"
image_family      = "ubuntu-2204-lts"
vm_cores          = 2
vm_memory_gb      = 4
boot_disk_size_gb = 20
data_disk_size_gb = 10

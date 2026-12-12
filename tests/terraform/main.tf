# A minimal root for this repository's own CI: terraform-check.yml runs fmt, init (no backend),
# validate and tflint on it. No provider, so no lock file and nothing to download.
terraform {
  required_version = ">= 1.10"
}

variable "name" {
  description = "Anything; only here so the root has an input."
  type        = string
  default     = "check"
}

output "greeting" {
  description = "Only here so the root has an output."
  value       = "hello, ${var.name}"
}

variable "region" {
  description = "AWS region"
  default     = "eu-central-1"
}

variable "db_name" {
  description = "DB name"
  type        = string
  default     = "mydb"
}

variable "db_admin_username" {
  description = "Username for the master DB user"
  type        = string
  default     = "myadmin"
}

variable "db_admin_password" {
  description = "Password for the master DB user"
  type        = string
  default   = "mypassword184"
}

variable "cluster_name" {
  default = "my-eks-cluster"
}

variable "cluster_version" {
  default = "1.31"
}

variable "eks_node_instance_type" {
  default = "t3.small"
}
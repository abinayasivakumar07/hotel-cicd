variable "subscription_id" {
  type    = string
  default = "207ba6e2-59f0-4fb3-ad7f-0602c64d08f1"
}

variable "location" {
  type    = string
  default = "uaenorth"
}

variable "project" {
  type    = string
  default = "hotelcicd"
}

variable "db_location" {
  type    = string
  default = "malaysiawest"
}
variable "app_port" {
  type    = number
  default = 3000
}
variable "alert_email" {
  type = string
}
terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
      version = "2.6.1"
    }
  }
}

provider "local" {
  # Configuration options
}

resource "local_file" "tf_localFile" {
    filename= "${path.model}/output.txt"
    content = "This is a local file created by Terraform."
}
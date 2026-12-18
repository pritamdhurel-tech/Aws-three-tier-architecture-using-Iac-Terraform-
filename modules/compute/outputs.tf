output "ubuntu_ami-id" {
    value = data.aws_ami.ubuntu.id
    description = "Extracting ubuntu ID using data block."
  
}

provider "aws" {
    region = "ap-south-1"
    profile = "3-Tier-Architecture-Project"
}

provider "aws" {
    alias = "cloudfrontRegion"
    region = "us-east-1"
    profile = "3-Tier-Architecture-Project"
}
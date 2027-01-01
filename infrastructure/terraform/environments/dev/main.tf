module "network" {
  source = "../../modules/network"

  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  enable_nat_gateway = true

  availability_zones = ["us-east-1a", "us-east-1b"]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_app_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  private_db_subnet_cidrs = [
    "10.0.21.0/24",
    "10.0.22.0/24"
  ]
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  vpc_id       = module.network.vpc_id
}

module "alb" {
  source = "../../modules/alb"

  project_name      = var.project_name
  security_group_id = module.security.alb_security_group_id
  public_subnet_ids = module.network.public_subnet_ids
  vpc_id            = module.network.vpc_id
}


module "ecs" {
  source = "../../modules/ecs"

  project_name = var.project_name
  aws_region   = var.aws_region

  api_image      = var.api_image
  frontend_image = var.frontend_image

  private_subnet_ids = module.network.private_app_subnet_ids
  security_group_id  = module.security.ecs_security_group_id

  api_target_group_arn      = module.alb.api_target_group_arn
  frontend_target_group_arn = module.alb.frontend_target_group_arn

  rds_master_secret_arn  = module.rds.db_master_secret_arn
  application_secret_arn = module.secrets.database_secret_arn

  db_host            = module.rds.db_instance_address
  db_port            = module.rds.db_instance_port
  database_name      = var.database_name
  rds_db_resource_id = module.rds.db_instance_resource_id
}


module "rds" {
  source = "../../modules/rds"

  project_name          = var.project_name
  private_db_subnet_ids = module.network.private_db_subnet_ids

  instance_class        = var.rds_instance_class
  database_name         = var.database_name
  master_username       = var.master_username
  rds_security_group_id = module.security.rds_security_group_id
}

module "secrets" {
  source = "../../modules/secrets"

  project_name = var.project_name
}
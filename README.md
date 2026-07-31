# Terraform AWS Modules — Deuna

Módulos Terraform reutilizables y agnósticos de ambiente/cuenta para infraestructura financiera en AWS (caso práctico Deuna! — Tarea 3). La composición por ambiente vive en el repositorio separado [`aws-terragrunt-infra-deuna`](https://github.com/edermr2018/aws-terragrunt-infra-deuna).

## Features

### Diseño de módulos
- ✅ **Agnósticos**: cero account IDs, regiones o ambientes hardcodeados — todo por variables
- ✅ **Un módulo por recurso**: versionado y prueba independientes, sin mega-módulos
- ✅ **Sin acoplamiento**: los módulos no se invocan entre sí; quien los conecta es Terragrunt
- ✅ **Creación condicional**: flags `create_*` para instanciar sin crear recursos
- ✅ **Backend delegado**: `backend "s3" {}` vacío que el consumidor rellena en runtime

### Seguridad
- ✅ **Least privilege dinámico**: policies armadas con `locals` + `dynamic "statement"` — sin ARNs autorizados no se emiten statements, nunca hay `*` por defecto
- ✅ **Cifrado KMS en reposo**: S3, Aurora y Secrets Manager cifrados con llave del cliente
- ✅ **Zero-trust de red**: SG de Aurora sin ingress por defecto; orígenes autorizados explícitamente por SG
- ✅ **Deny fuera de cuenta**: resource policy del secreto con `aws:PrincipalAccount`
- ✅ **Anti-ciclo por diseño**: ARNs de roles IAM referenciados como strings determinísticos (`arn:aws:iam::<account>:role/<name>`) para romper dependencias circulares

### Datos financieros
- ✅ **Lifecycle S3**: STANDARD → STANDARD_IA (30d) → GLACIER (60d) + expiración configurable
- ✅ **Versionado S3** y limpieza de versiones no vigentes y multipart uploads incompletos
- ✅ **Backups automatizados** de Aurora con ventana y retención configurables
- ✅ **Password seguro**: generado con `random_password`, set de caracteres compatible con RDS (sin `/`, `@`, `"`, espacio)
- ✅ **Tags de clasificación** (`DataClassification`) propagados a todos los recursos

## Requirements

| Name      | Version  |
| --------- | -------- |
| terraform | ~> 1.0   |
| aws       | >= 5.0.0 |

## Estructura del repositorio

```
modules/
├── vpc/                  # Red: VPC, subnets públicas/privadas/database, IGW, NAT opcional
│   ├── main.tf
│   ├── networking.tf     # IGW, NAT, route tables
│   ├── subnets.tf        # Subnets por AZ
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── backend.tf
├── kms/                  # Llave simétrica, key policy least-privilege, rotación automática
├── s3/                   # Bucket cifrado KMS, versionado, lifecycle, sin acceso público
├── rds/                  # Cluster Aurora PostgreSQL, SG dedicado, writer + N readers
└── secrets-manager/      # Secreto pgadmin, password aleatorio, resource policy
```

Cada módulo sigue la misma convención: `main.tf` (recursos), `variables.tf` (inputs documentados), `outputs.tf` (contrato hacia el consumidor), `versions.tf` y `backend.tf`.

## Quick Start

Los módulos se consumen desde Terragrunt como source remoto:

```hcl
terraform {
  source = "git::https://github.com/edermr2018/aws-terraform-modules-deuna.git//modules/kms?ref=main"
}

inputs = {
  name                   = "deuna-data-key"
  key_admin_arns         = []
  key_service_principals = ["s3.amazonaws.com", "rds.amazonaws.com", "secretsmanager.amazonaws.com"]
  tags                   = { Environment = "stage", "data-classification" = "confidential" }
}
```

> ⚠️ **Versionado**: actualmente se consume `ref=main` por agilidad de entrega. El objetivo declarado es taggear releases semánticos (`v1.0.0`) y consumir tags fijos — builds reproducibles.

## Módulos

### `vpc`

Red base del ambiente: VPC con DNS habilitado, subnets públicas/privadas/database por AZ, Internet Gateway y NAT Gateway opcional.

| Variable clave       | Descripción                                | Default |
| -------------------- | ------------------------------------------ | ------- |
| `vpc_cidr_block`     | CIDR de la VPC                             | n/a     |
| `azs`                | Availability zones                         | n/a     |
| `enable_nat_gateway` | NAT para salida de subnets privadas        | `false` |

Outputs principales: `vpc_id`, `private_subnet_ids`, `public_subnet_ids`, `database_subnet_ids`, `estimated_nat_monthly_cost_usd` (hace visible el costo de la decisión de NAT).

### `kms`

Llave simétrica (`SYMMETRIC_DEFAULT`) con rotación automática. Key policy con tres audiencias separadas:

| Variable clave            | Descripción                                                | Default |
| ------------------------- | ---------------------------------------------------------- | ------- |
| `key_admin_arns`          | Administradores de la llave                                | n/a     |
| `key_usage_arns`          | Roles autorizados a cifrar/descifrar                       | `[]`    |
| `key_service_principals`  | Servicios AWS (con condición `kms:CallerAccount`)          | `[]`    |
| `enable_key_rotation`     | Rotación automática anual                                  | `true`  |
| `deletion_window_in_days` | Ventana de borrado (7-30)                                  | `30`    |

Outputs: `key_id`, `key_arn`, `alias_name`, `alias_arn`. El statement del root account (siempre presente) delega la administración a IAM como red de seguridad.

### `s3`

Bucket para datos financieros con defaults seguros:

| Variable clave        | Descripción                                  | Default                |
| --------------------- | -------------------------------------------- | ---------------------- |
| `bucket_name`         | Nombre del bucket                            | n/a                    |
| `encryption_algorithm`| `aws:kms` o `AES256`                         | `aws:kms`              |
| `kms_master_key_id`   | ARN de la llave KMS                          | `null`                 |
| `owner_controls`      | Object ownership                             | `BucketOwnerEnforced`  |
| `enable_versioning`   | Versionado                                   | `true`                 |
| `object_expiration`   | Días para expirar objetos (>60 por S3)       | `0`                    |
| `bucket_policy`       | Policy inyectable (ej. deny no-TLS)          | `{}`                   |

Outputs: `bucket_name`, `bucket_arn`, `bucket_domain_name`.

### `rds`

Cluster Aurora PostgreSQL con security group dedicado:

| Variable clave               | Descripción                                       | Default             |
| ---------------------------- | ------------------------------------------------- | ------------------- |
| `cluster_identifier`         | Identificador del cluster                         | n/a                 |
| `vpc_id` / `private_subnet_ids` | Red donde vive el cluster                      | n/a                 |
| `allowed_security_group_ids` | SGs autorizados a `db_port` (vacío = sin ingress) | `[]`                |
| `db_engine` / `db_engine_version` | Motor                                        | `aurora-postgresql` |
| `reader_count`               | Instancias reader (0 stage / ≥1 prod)             | `0`                 |
| `storage_encrypted` + `kms_key_id` | Cifrado en reposo                           | `true`              |
| `backup_retention_period`    | Días de retención de backups                      | `7`                 |
| `deletion_protection`        | Protección contra borrado                         | `false`             |

Outputs: `cluster_endpoint` (writer), `cluster_reader_endpoint`, `cluster_port`, `security_group_id` (para autorizar futuros orígenes), `writer_instance_id`, `reader_instance_ids`.

### `secrets-manager`

Secreto para credenciales `pgadmin` con payload JSON `{username, password, engine, dbname}`:

| Variable clave              | Descripción                                        | Default |
| --------------------------- | -------------------------------------------------- | ------- |
| `secret_name`               | Nombre del secreto                                 | n/a     |
| `kms_key_id`                | Llave KMS de cifrado                               | n/a     |
| `generate_random_password`  | Password aleatorio vs provisto                     | `true`  |
| `secret_access_arns`        | ARNs con `GetSecretValue` (vacío = solo IAM)       | `[]`    |

Outputs: `secret_arn`, `secret_name`, `username`, `password` (**sensitive** — consumido por `rds` vía Terragrunt; la credencial nunca toca el repositorio).

> ⚠️ **Nota**: `ignore_changes` sobre `secret_string` evita drift cuando la rotación posterior actualice el password.

## Security Defaults

Los defaults de cada módulo son los valores seguros — hay que optar explícitamente por relajarlos:

- ✅ **Public Access Block**: las 4 dimensiones en `true` (S3)
- ✅ **Cifrado en reposo**: habilitado en S3, Aurora y Secrets Manager
- ✅ **`publicly_accessible = false`** en instancias de Aurora
- ✅ **`BucketOwnerEnforced`**: ACLs deshabilitadas (estándar moderno de S3)
- ✅ **Rotación de llave KMS**: habilitada
- ✅ **SG sin ingress por defecto**: nadie accede a Aurora sin autorización explícita

## Cost Optimization

- **NAT Gateway opcional** con costo estimado visible en un output — apagado donde no se necesita
- **`reader_count = 0`** por defecto: los readers de Aurora se pagan solo donde la HA lo justifica
- **`bucket_key_enabled`**: reduce el costo de llamadas a KMS desde S3
- **Lifecycle a IA/Glacier**: tiering automático de datos financieros fríos
- **Limpieza automática**: versiones no vigentes y multipart uploads incompletos no acumulan storage

## Testing

```bash
cd modules/kms/
terraform init -backend=false
terraform validate
terraform fmt -check
```

La validación de seguridad (`tflint`, `tfsec`, `checkov`) corre en el pipeline del repositorio consumidor antes de cada plan/apply. Roadmap: CI propio por módulo con matriz.

## Authors

Creado y mantenido por **Eder Mena**.

## Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS KMS Best Practices](https://docs.aws.amazon.com/kms/latest/developerguide/best-practices.html)
- [S3 Security Best Practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)
- [Aurora PostgreSQL](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.AuroraPostgreSQL.html)
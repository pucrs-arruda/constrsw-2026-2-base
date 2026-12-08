locals {
  realm_file = abspath("${path.module}/../../../dev.local/services/keycloak/constrsw.json")
  realm      = jsondecode(file(local.realm_file))
  clients    = { for client in local.realm.clients : client.clientId => client }
}

resource "aws_secretsmanager_secret" "oauth_client" {
  name        = "constrsw/dev/identity/oauth-client"
  description = "Clientes oauth e oauth-admin do Keycloak no EKS (${var.name})."
  kms_key_id  = var.kms_key_arn
  tags        = var.tags
}

resource "aws_secretsmanager_secret_version" "oauth_client" {
  secret_id = aws_secretsmanager_secret.oauth_client.id
  secret_string = jsonencode({
    client_id           = local.clients["oauth"].clientId
    client_secret       = local.clients["oauth"].secret
    admin_client_id     = local.clients["oauth-admin"].clientId
    admin_client_secret = local.clients["oauth-admin"].secret
    issuer              = "http://keycloak:8080/realms/constrsw"
  })
}

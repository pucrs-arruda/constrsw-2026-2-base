# dev.cloud

Pipeline de CI/CD do ambiente `dev.cloud` no repositório base. O Terraform cria a infraestrutura AWS. O workflow de serviços constrói os Dockerfiles e publica as imagens no Amazon EKS. O mesmo workflow publica o frontend no bucket privado do módulo `edge`, atrás do CloudFront.

A região do projeto é `us-east-2`. Todo recurso regional fica nessa região. O certificado do CloudFront, quando há domínio, é a única peça em `us-east-1`.

Nada neste diretório guarda senha, client secret ou a senha compartilhada de desenvolvimento. As senhas nascem com `random_password` e ficam no Secrets Manager, cifradas pela chave KMS do ambiente.

## Bootstrap manual

Este root **não** faz parte dos workflows. Ele existe porque o bucket de state e o provedor OIDC precisam existir antes da pipeline.

```bash
cd infrastructure/dev.cloud/bootstrap
terraform init
terraform apply
```

Anote os outputs e grave-os como **variables** do repositório (não como secrets de access key):

| Variable | Output |
| --- | --- |
| `AWS_REGION` | `us-east-2` |
| `AWS_ACCOUNT_ID` | conta do projeto |
| `TF_STATE_BUCKET` | `state_bucket` |
| `TF_STATE_KMS_KEY_ID` | `state_kms_key_arn` |

O apply cria três papéis com `sts:AssumeRoleWithWebIdentity`, `aud` `sts.amazonaws.com` e `sub` restrito a `pucrs-arruda/constrsw-2026-2-base`:

- `constrsw-dev-terraform-plan` — leitura e lock do state. O token de pull request não traz `environment` nem `refs/heads/main`; o subject fica `repo:...:pull_request` e o workflow só dispara para PRs com base `main`.
- `constrsw-dev-terraform-apply` — apply. O subject desta organização inclui os IDs da organização e do repositório e termina em `environment:dev.cloud`. O token também precisa do claim `ref` `refs/heads/main`.
- `constrsw-dev-deploy` — push no ECR, rollout no namespace `constrsw` e publicação do SPA no bucket `constrsw-dev-spa-<conta>`. Mesma restrição de environment, subject e branch.

## GitHub

Proteja a branch `main`. Crie o environment `dev.cloud` com revisores obrigatórios e com deploys limitados a `main`. Não marque o apply como autoaprovado. O `-auto-approve` dos workflows só dispensa o prompt do Terraform; a revisão continua no environment.

O environment protege o apply e também o rollout, porque os dois papéis só aceitam o token desse environment. Não há access key de longa duração.

O state usa o backend S3, chave `constrsw/dev.cloud/terraform.tfstate`, `encrypt = true`, a KMS do bootstrap e `use_lockfile = true`. Não há tabela DynamoDB.

## terraform.yml

- Pull request para `main` com mudança em `infrastructure/dev.cloud/**`: `terraform fmt -check`, `validate` e `plan` com o papel de plan. O plan vai para um comentário do PR.
- Push na `main`, na mesma trilha: `terraform apply` no environment `dev.cloud` com o papel de apply. Em seguida o job aplica o namespace `constrsw`, o NodeClass `eks.amazonaws.com/v1`, o NodePool `dev`, o Ingress de `oauth` e `api`, as network policies, o ADOT e o Job que cria os oito bancos. Os Deployments dos serviços ficam fora do state. O IdP é o Keycloak no namespace `constrsw` (`http://keycloak:8080/realms/constrsw`). Não há user pool Cognito.
- Quando o Ingress publica o ALB, o job grava o hostname e roda o apply de novo para colocar o ALB atrás do CloudFront.

## services.yml

Roda no push da `main`. A matriz tem os doze serviços de backend. Cada item só executa quando muda o diretório do serviço, o ponteiro do submódulo ou o manifesto correspondente. O build usa o Dockerfile do contexto e envia a tag do SHA e a tag `dev` para o ECR `constrsw/<container_name>`. O `kubectl rollout status` precisa terminar para o job ficar verde. `fail-fast` está desligado.

O frontend entra num job à parte, quando muda o submódulo `frontend`. O job roda `npm ci` e `npm run build` com Node 22, envia `dist/closed-cras/browser` para o bucket do SPA (assets com cache longo, `index.html` com `no-cache`) e invalida a distribuição CloudFront `constrsw dev.cloud`. O CloudFront manda `/api` ao BFF sem tirar o prefixo, porque o Angular usa `bffBaseUrl: '/api'`. Rotas sem extensão de arquivo caem em `index.html`. A escrita nesse bucket só existe depois de um novo apply do bootstrap.

## Ordem

1. Aplicar `infrastructure/dev.cloud/bootstrap` à mão, na região `us-east-2`.
2. Configurar as variables e o environment `dev.cloud`.
3. Abrir o PR de `infrastructure/dev.cloud` e ler o plan.
4. Fazer merge em `main` e aprovar o apply.
5. Publicar os serviços. Uma mudança só dentro do submódulo entra aqui quando o ponteiro é atualizado neste repositório.

O Amazon Managed Grafana usa IAM Identity Center (`AWS_SSO`). Sem isso o apply do workspace falha. Canaries, NAT Gateway, EKS, Aurora e DocumentDB geram custo; remova o que não for manter.

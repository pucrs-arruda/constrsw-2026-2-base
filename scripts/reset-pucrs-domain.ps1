# Limpa os dados de domínio e recria uma massa coerente da PUCRS (campus Porto Alegre,
# Escola Politécnica, semestre 2026/2). Não mexe em Keycloak, Sonar nem no histórico do Flyway.
#
# Uso, na raiz do repositório, com os containers postgresql e mongodb no ar:
#   powershell -File scripts/reset-pucrs-domain.ps1

$ErrorActionPreference = "Stop"

$domain = Join-Path $PSScriptRoot "pucrs-domain"
$schema = Join-Path (Split-Path $PSScriptRoot -Parent) "backend\resources\db\init\001-schema.sql"

function Assert-Container([string]$Name) {
    $running = docker inspect -f "{{.State.Running}}" $Name 2>$null
    if ($LASTEXITCODE -ne 0 -or $running.Trim() -ne "true") {
        throw "O container '$Name' não está em execução."
    }
}

function Invoke-Psql([string]$Database, [string]$File) {
    docker cp $File "postgresql:/tmp/pucrs-seed.sql" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Não foi possível copiar $File para o PostgreSQL." }
    docker exec postgresql psql -U postgres -v ON_ERROR_STOP=1 -d $Database -f /tmp/pucrs-seed.sql
    if ($LASTEXITCODE -ne 0) { throw "Falha ao aplicar $File no banco $Database." }
}

Assert-Container "postgresql"
Assert-Container "mongodb"

$hasCanonicalResources = docker exec postgresql psql -U postgres -d resources -tA -c "SELECT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'resources' AND column_name = 'code');"
if ($LASTEXITCODE -ne 0) { throw "Não foi possível inspecionar o banco resources." }

if ($hasCanonicalResources.Trim() -ne "t") {
    Write-Host "O banco resources ainda está no esquema antigo. Aplicando o esquema do serviço."
    Invoke-Psql "resources" (Join-Path $domain "resources-repair.sql")
    if (-not (Test-Path $schema)) { throw "Esquema canônico não encontrado: $schema" }
    Invoke-Psql "resources" $schema
}

$postgres = @(
    @{ Database = "employees"; File = "employees-postgres.sql" },
    @{ Database = "professors"; File = "professors.sql" },
    @{ Database = "courses"; File = "courses.sql" },
    @{ Database = "students"; File = "students.sql" },
    @{ Database = "resources"; File = "resources.sql" },
    @{ Database = "rooms"; File = "rooms.sql" },
    @{ Database = "classes"; File = "classes.sql" },
    @{ Database = "lessons"; File = "lessons.sql" },
    @{ Database = "reservations"; File = "reservations.sql" }
)

foreach ($step in $postgres) {
    Write-Host "PostgreSQL $($step.Database)"
    Invoke-Psql $step.Database (Join-Path $domain $step.File)
}

Write-Host "MongoDB employees"
docker cp (Join-Path $domain "employees.js") "mongodb:/tmp/pucrs-employees.js" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Não foi possível copiar a massa de employees para o MongoDB." }
docker exec mongodb sh -c 'mongosh --quiet -u "$MONGODB_USERNAME" -p "$MONGODB_PASSWORD" --authenticationDatabase constrsw employees /tmp/pucrs-employees.js'
if ($LASTEXITCODE -ne 0) { throw "Falha ao gravar os funcionários no MongoDB." }

Write-Host ""
Write-Host "Contagens"
$summary = @"
SELECT 'classes' AS banco, count(*) FROM classes
UNION ALL SELECT 'class_students', count(*) FROM class_students
UNION ALL SELECT 'avaliacoes', count(*) FROM avaliacoes;
"@
docker exec postgresql psql -U postgres -d classes -c $summary
docker exec postgresql psql -U postgres -d courses -c "SELECT 'courses' AS banco, count(*) FROM course UNION ALL SELECT 'referencias', count(*) FROM bibliographic_reference UNION ALL SELECT 'plano', count(*) FROM syllabus_item;"
docker exec postgresql psql -U postgres -d students -c "SELECT 'students' AS banco, count(*) FROM students UNION ALL SELECT 'matriculas', count(*) FROM academic_enrollments;"
docker exec postgresql psql -U postgres -d professors -c "SELECT 'professors' AS banco, count(*) FROM professor UNION ALL SELECT 'titulos', count(*) FROM academic_degree;"
docker exec postgresql psql -U postgres -d rooms -c "SELECT 'rooms' AS banco, count(*) FROM rooms UNION ALL SELECT 'acessibilidade', count(*) FROM accessibility_features UNION ALL SELECT 'sala_recurso', count(*) FROM room_resources;"
docker exec postgresql psql -U postgres -d resources -c "SELECT 'resources' AS banco, count(*) FROM resources UNION ALL SELECT 'tags', count(*) FROM resource_tags UNION ALL SELECT 'ocorrencias', count(*) FROM occurrences;"
docker exec postgresql psql -U postgres -d lessons -c "SELECT 'aulas' AS banco, count(*) FROM aula UNION ALL SELECT 'topicos', count(*) FROM topico_aula;"
docker exec postgresql psql -U postgres -d reservations -c "SELECT 'reservations' AS banco, count(*) FROM reservations UNION ALL SELECT 'recursos', count(*) FROM reservation_resources UNION ALL SELECT 'detalhes', count(*) FROM details;"

Write-Host ""
Write-Host "Massa da Escola Politécnica (PUCRS), campus Porto Alegre, semestre 2026/2."

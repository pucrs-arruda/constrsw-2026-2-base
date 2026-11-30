# base

## Dados locais de demonstração — Grupo 02

Com a stack no ar, execute `DEMO_CONFIRM_LOCAL=yes python3 scripts/seed-lessons-demo.py`.
O seed cria três disciplinas (`DEMO-G02-001` a `003`), com bibliografia e itens do plano,
e os professores fictícios Ana Demo, Bruno Demo e Carla Demo, vinculados a funcionários
de demonstração no MongoDB. Usa as contas de laboratório e não altera papéis de usuários.
Pode ser repetido: preserva registros existentes e não duplica os catálogos.

Execute somente no ambiente local. As URLs podem ser ajustadas com `DEMO_OAUTH_URL`,
`DEMO_BFF_URL` e `DEMO_PROFESSORS_URL`; credenciais com `DEMO_USERNAME`, `DEMO_PASSWORD`,
`DEMO_ADMIN_USERNAME` e `DEMO_ADMIN_PASSWORD`. Não registre os valores dessas variáveis.
Na SPA (`http://localhost:4200`), entre como coordenador, abra Turmas → Nova turma e
selecione disciplina, professor e sala. O BFF inclui o módulo de Professors; Employees
aceita os nomes `coordinator` e `coordenador` para leitura, mantendo escrita exclusiva
do papel `funcionario`.

Aulas avulsas e tópicos funcionam na stack real. A geração automática depende de
`weeklySlots` em Classes, campo ainda ausente nessa revisão; a API retorna 400 nessa
situação. Edição como professor depende do claim `professorId` vinculado à turma.

As adaptações de build ficam em `infrastructure/dev.local/services/{rooms,courses,employees}/Dockerfile`,
com os contextos apontando aos submódulos originais. Rooms copia `openapi.yaml` e `schemas/`;
Courses usa Maven Central; Employees aplica o alias de leitura na imagem. Não é
necessário publicar commits nos repositórios desses três domínios.

-- Disciplinas da Escola Politécnica, semestre de referência 2026/2.
-- Códigos no formato histórico da PUCRS (grupo + créditos). São identificadores
-- desta massa, estáveis entre courses, students e classes.
BEGIN;

TRUNCATE TABLE syllabus_item, bibliographic_reference, course CASCADE;

INSERT INTO course (id, code, name, syllabus, workload_hours, enabled) VALUES
  ('04111111-1111-4111-8111-111111111101', '98720-04', 'Construção de Software',
   'Construção incremental de um sistema distribuído no campus da PUCRS: contratos, testes, integração e entrega do incremento da Escola Politécnica.',
   60, TRUE),
  ('04111111-1111-4111-8111-111111111102', '98705-04', 'Banco de Dados',
   'Modelagem relacional, SQL e transações, com laboratório no prédio 30 aplicadas ao domínio acadêmico da PUCRS.',
   60, TRUE),
  ('04111111-1111-4111-8111-111111111103', '98710-04', 'Engenharia de Software',
   'Requisitos, projeto e arquitetura de software no contexto dos cursos de computação da Escola Politécnica.',
   60, TRUE),
  ('04111111-1111-4111-8111-111111111104', '98701-04', 'Algoritmos e Estruturas de Dados I',
   'Estruturas lineares, árvores e grafos, com exemplos do calendário acadêmico e da alocação de salas da PUCRS.',
   60, TRUE),
  ('04111111-1111-4111-8111-111111111105', '98740-02', 'Redes de Computadores',
   'Camadas, protocolos e aplicações de rede, incluindo o acesso remoto às aulas do prédio 32.',
   30, TRUE);

INSERT INTO bibliographic_reference (id, course_id, title, authors, publisher, year, edition, type, enabled) VALUES
  ('05111111-1111-4111-8111-111111111101', '04111111-1111-4111-8111-111111111101', 'Engenharia de Software', 'Ian Sommerville', 'Pearson', 2019, '10', 'BASIC', TRUE),
  ('05111111-1111-4111-8111-111111111102', '04111111-1111-4111-8111-111111111101', 'Test-Driven Development by Example', 'Kent Beck', 'Addison-Wesley', 2002, '1', 'SUPPLEMENTARY', TRUE),
  ('05111111-1111-4111-8111-111111111103', '04111111-1111-4111-8111-111111111102', 'Sistemas de Banco de Dados', 'Ramez Elmasri; Shamkant B. Navathe', 'Pearson', 2019, '7', 'BASIC', TRUE),
  ('05111111-1111-4111-8111-111111111104', '04111111-1111-4111-8111-111111111102', 'Sistema de Banco de Dados', 'Abraham Silberschatz; Henry F. Korth; S. Sudarshan', 'McGraw Hill', 2020, '7', 'SUPPLEMENTARY', TRUE),
  ('05111111-1111-4111-8111-111111111105', '04111111-1111-4111-8111-111111111103', 'Engenharia de Software: Uma Abordagem Profissional', 'Roger S. Pressman; Bruce R. Maxim', 'AMGH', 2021, '9', 'BASIC', TRUE),
  ('05111111-1111-4111-8111-111111111106', '04111111-1111-4111-8111-111111111104', 'Algoritmos: Teoria e Prática', 'Thomas H. Cormen; Charles E. Leiserson; Ronald L. Rivest; Clifford Stein', 'Elsevier', 2012, '3', 'BASIC', TRUE),
  ('05111111-1111-4111-8111-111111111107', '04111111-1111-4111-8111-111111111105', 'Redes de Computadores e a Internet', 'James F. Kurose; Keith W. Ross', 'Pearson', 2021, '8', 'BASIC', TRUE);

INSERT INTO syllabus_item (id, course_id, kind, statement, item_order, enabled) VALUES
  ('06111111-1111-4111-8111-111111111101', '04111111-1111-4111-8111-111111111101', 'CONTENT', 'Integração contínua, testes de aceitação e entrega do incremento.', 1, TRUE),
  ('06111111-1111-4111-8111-111111111102', '04111111-1111-4111-8111-111111111101', 'CONTENT', 'Contratos entre microsserviços e composição da visão do semestre.', 2, TRUE),
  ('06111111-1111-4111-8111-111111111103', '04111111-1111-4111-8111-111111111101', 'CRITERION', 'Prova prática no laboratório 32-201 e trabalho de construção da turma.', 3, TRUE),
  ('06111111-1111-4111-8111-111111111104', '04111111-1111-4111-8111-111111111101', 'BIBLIOGRAPHY', 'Sommerville, capítulos de requisitos, arquitetura e evolução.', 4, TRUE),
  ('06111111-1111-4111-8111-111111111201', '04111111-1111-4111-8111-111111111102', 'CONTENT', 'Modelagem relacional e consultas SQL do domínio acadêmico.', 1, TRUE),
  ('06111111-1111-4111-8111-111111111202', '04111111-1111-4111-8111-111111111102', 'CONTENT', 'Transações, índices e integridade no PostgreSQL.', 2, TRUE),
  ('06111111-1111-4111-8111-111111111203', '04111111-1111-4111-8111-111111111102', 'CRITERION', 'Relatórios de laboratório no prédio 30.', 3, TRUE),
  ('06111111-1111-4111-8111-111111111204', '04111111-1111-4111-8111-111111111102', 'BIBLIOGRAPHY', 'Elmasri e Navathe, modelo relacional e SQL.', 4, TRUE),
  ('06111111-1111-4111-8111-111111111301', '04111111-1111-4111-8111-111111111103', 'CONTENT', 'Levantamento de requisitos e casos de uso da secretaria acadêmica.', 1, TRUE),
  ('06111111-1111-4111-8111-111111111302', '04111111-1111-4111-8111-111111111103', 'CONTENT', 'Projeto e documentação da arquitetura.', 2, TRUE),
  ('06111111-1111-4111-8111-111111111303', '04111111-1111-4111-8111-111111111103', 'CRITERION', 'Seminário de arquitetura e trabalho em grupo.', 3, TRUE),
  ('06111111-1111-4111-8111-111111111304', '04111111-1111-4111-8111-111111111103', 'BIBLIOGRAPHY', 'Pressman e Maxim, processos e projeto de software.', 4, TRUE),
  ('06111111-1111-4111-8111-111111111401', '04111111-1111-4111-8111-111111111104', 'CONTENT', 'Listas, pilhas, filas e complexidade.', 1, TRUE),
  ('06111111-1111-4111-8111-111111111402', '04111111-1111-4111-8111-111111111104', 'CONTENT', 'Árvores, grafos e percursos.', 2, TRUE),
  ('06111111-1111-4111-8111-111111111403', '04111111-1111-4111-8111-111111111104', 'CRITERION', 'Duas provas escritas e exercícios semanais.', 3, TRUE),
  ('06111111-1111-4111-8111-111111111404', '04111111-1111-4111-8111-111111111104', 'BIBLIOGRAPHY', 'Cormen e colaboradores, partes de estruturas de dados.', 4, TRUE),
  ('06111111-1111-4111-8111-111111111501', '04111111-1111-4111-8111-111111111105', 'CONTENT', 'Camadas, protocolos e o modelo da Internet.', 1, TRUE),
  ('06111111-1111-4111-8111-111111111502', '04111111-1111-4111-8111-111111111105', 'CONTENT', 'Aplicação e transporte em aula remota.', 2, TRUE),
  ('06111111-1111-4111-8111-111111111503', '04111111-1111-4111-8111-111111111105', 'CRITERION', 'Trabalho de captura e análise de tráfego.', 3, TRUE),
  ('06111111-1111-4111-8111-111111111504', '04111111-1111-4111-8111-111111111105', 'BIBLIOGRAPHY', 'Kurose e Ross, camadas de aplicação e transporte.', 4, TRUE);

COMMIT;

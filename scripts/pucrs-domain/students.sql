-- Alunos de Ciência da Computação e Engenharia de Software, campus Porto Alegre.
-- A matrícula acadêmica (course_code/course_name) usa a disciplina de courses.
BEGIN;

TRUNCATE TABLE academic_enrollments, students CASCADE;

INSERT INTO students (id, enabled, registration_number, name, email, birth_date, phone, honors) VALUES
  ('07111111-1111-4111-8111-111111111101', TRUE, '24104521', 'Marina Lopes Eich', 'marina.eich@edu.pucrs.br', '2005-04-12', '51992001001', NULL),
  ('07111111-1111-4111-8111-111111111102', TRUE, '24104538', 'João Pedro Scheffer', 'joao.scheffer@edu.pucrs.br', '2004-11-02', '51992001002', NULL),
  ('07111111-1111-4111-8111-111111111103', TRUE, '23109812', 'Laura Becker Silveira', 'laura.silveira@edu.pucrs.br', '2003-07-19', '51992001003', NULL),
  ('07111111-1111-4111-8111-111111111104', TRUE, '23110277', 'Gabriel Antunes Rocha', 'gabriel.rocha@edu.pucrs.br', '2003-01-28', '51992001004', NULL),
  ('07111111-1111-4111-8111-111111111105', TRUE, '22108741', 'Sofia Martins Klein', 'sofia.klein@edu.pucrs.br', '2002-09-05', '51992001005', 'cum laude'),
  ('07111111-1111-4111-8111-111111111106', TRUE, '25101203', 'Pedro Henrique Duarte', 'pedro.duarte@edu.pucrs.br', '2006-02-17', '51992001006', NULL),
  ('07111111-1111-4111-8111-111111111107', TRUE, '24105690', 'Isabela Duarte Fontes', 'isabela.fontes@edu.pucrs.br', '2005-12-09', '51992001007', NULL);

INSERT INTO academic_enrollments (id, enabled, student_id, course_code, course_name, admission_term, status, start_date, end_date) VALUES
  ('08111111-1111-4111-8111-111111111101', TRUE, '07111111-1111-4111-8111-111111111101', '98720-04', 'Construção de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111102', TRUE, '07111111-1111-4111-8111-111111111101', '98705-04', 'Banco de Dados', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111103', TRUE, '07111111-1111-4111-8111-111111111102', '98720-04', 'Construção de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111104', TRUE, '07111111-1111-4111-8111-111111111102', '98705-04', 'Banco de Dados', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111105', TRUE, '07111111-1111-4111-8111-111111111102', '98740-02', 'Redes de Computadores', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111106', TRUE, '07111111-1111-4111-8111-111111111103', '98720-04', 'Construção de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111107', TRUE, '07111111-1111-4111-8111-111111111103', '98710-04', 'Engenharia de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111108', TRUE, '07111111-1111-4111-8111-111111111104', '98720-04', 'Construção de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111109', TRUE, '07111111-1111-4111-8111-111111111104', '98710-04', 'Engenharia de Software', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111110', TRUE, '07111111-1111-4111-8111-111111111105', '98720-04', 'Construção de Software', '2026/1', 'graduated', '2026-03-02', '2026-07-04'),
  ('08111111-1111-4111-8111-111111111111', TRUE, '07111111-1111-4111-8111-111111111105', '98705-04', 'Banco de Dados', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111112', TRUE, '07111111-1111-4111-8111-111111111106', '98705-04', 'Banco de Dados', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111113', TRUE, '07111111-1111-4111-8111-111111111106', '98701-04', 'Algoritmos e Estruturas de Dados I', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111114', TRUE, '07111111-1111-4111-8111-111111111107', '98701-04', 'Algoritmos e Estruturas de Dados I', '2026/2', 'active', '2026-08-03', NULL),
  ('08111111-1111-4111-8111-111111111115', TRUE, '07111111-1111-4111-8111-111111111107', '98740-02', 'Redes de Computadores', '2026/2', 'active', '2026-08-03', NULL);

COMMIT;

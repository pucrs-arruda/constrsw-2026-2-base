-- Equipamentos dos prédios 32 e 30. Os mesmos ids estão em rooms.room_resources
-- e em reservations.reservation_resources.
BEGIN;

TRUNCATE TABLE occurrences, resource_tags, resources CASCADE;

INSERT INTO resources (id, code, name, type, active, enabled) VALUES
  ('0b111111-1111-4111-8111-111111111101', 'PROJ-32-201', 'Projetor Epson do laboratório 32-201', 'PROJECTOR', TRUE, TRUE),
  ('0b111111-1111-4111-8111-111111111102', 'NOTE-32-201', 'Notebook de demonstração do laboratório 32-201', 'NOTEBOOK', TRUE, TRUE),
  ('0b111111-1111-4111-8111-111111111103', 'PROJ-32-204', 'Projetor da sala 32-204', 'PROJECTOR', TRUE, TRUE),
  ('0b111111-1111-4111-8111-111111111104', 'MIC-32-301', 'Microfone sem fio do auditório 32-301', 'MICROPHONE', TRUE, TRUE),
  ('0b111111-1111-4111-8111-111111111105', 'CAM-30-105', 'Câmera do laboratório de banco de dados', 'CAMERA', TRUE, TRUE),
  ('0b111111-1111-4111-8111-111111111106', 'KIT-32-201', 'Kit de primeiros socorros do laboratório 32-201', 'HEALTH_KIT', FALSE, TRUE),
  ('0b111111-1111-4111-8111-111111111107', 'CABO-HDMI-01', 'Cabo HDMI da sala 32-204', 'CABLE', TRUE, TRUE);

INSERT INTO resource_tags (resource_id, tag) VALUES
  ('0b111111-1111-4111-8111-111111111101', 'audiovisual'),
  ('0b111111-1111-4111-8111-111111111101', 'predio-32'),
  ('0b111111-1111-4111-8111-111111111102', 'laboratorio'),
  ('0b111111-1111-4111-8111-111111111102', 'predio-32'),
  ('0b111111-1111-4111-8111-111111111103', 'audiovisual'),
  ('0b111111-1111-4111-8111-111111111103', 'predio-32'),
  ('0b111111-1111-4111-8111-111111111104', 'audiovisual'),
  ('0b111111-1111-4111-8111-111111111104', 'auditorio'),
  ('0b111111-1111-4111-8111-111111111105', 'laboratorio'),
  ('0b111111-1111-4111-8111-111111111105', 'predio-30'),
  ('0b111111-1111-4111-8111-111111111106', 'saude'),
  ('0b111111-1111-4111-8111-111111111106', 'predio-32'),
  ('0b111111-1111-4111-8111-111111111107', 'audiovisual'),
  ('0b111111-1111-4111-8111-111111111107', 'predio-32');

INSERT INTO occurrences (
  id, resource_id, description, type, priority, status, enabled,
  resolution, reported_by, resolved_by, created_at, resolved_at
) VALUES
  ('0c111111-1111-4111-8111-111111111101',
   '0b111111-1111-4111-8111-111111111101',
   'Lâmpada do projetor Epson da sala 32-201 oscila desde a aula de Construção de Software de 30/11/2026.',
   'MALFUNCTION', 'HIGH', 'OPEN', TRUE,
   NULL, '01111111-1111-4111-8111-111111111101', NULL,
   '2026-11-30 18:40:00-03', NULL),
  ('0c111111-1111-4111-8111-111111111102',
   '0b111111-1111-4111-8111-111111111107',
   'Cabo HDMI da sala 32-204 apresentava mau contato na aula de Engenharia de Software de 26/11/2026.',
   'MALFUNCTION', 'MEDIUM', 'RESOLVED', TRUE,
   'Cabo substituído pela técnica de laboratório antes do fim da aula.',
   '01111111-1111-4111-8111-111111111103',
   '01111111-1111-4111-8111-111111111104',
   '2026-11-26 15:10:00-03', '2026-11-26 16:40:00-03');

COMMIT;

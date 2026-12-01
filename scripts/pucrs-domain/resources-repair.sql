-- O volume ainda pode ter a tabela antiga (id, name, type, tags jsonb),
-- sem code/enabled/ocorrências. O serviço em execução já lê o esquema canônico.
SET lock_timeout = '8s';
DROP TABLE IF EXISTS occurrences, resource_tags, resources CASCADE;
DROP TYPE IF EXISTS resource_type, occurrence_type, occurrence_status, occurrence_priority CASCADE;
DROP FUNCTION IF EXISTS enforce_resource_tags_max() CASCADE;
DROP FUNCTION IF EXISTS set_updated_at() CASCADE;
DROP FUNCTION IF EXISTS prevent_resource_code_change() CASCADE;
DROP FUNCTION IF EXISTS prevent_resolved_occurrence_change() CASCADE;
DROP FUNCTION IF EXISTS prevent_illegal_occurrence_transition() CASCADE;
DROP FUNCTION IF EXISTS prevent_occurrence_identity_change() CASCADE;

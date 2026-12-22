# Modelo de Dados Relacional (PostgreSQL + Multi-Tenant + RLS)

Este esquema foi desenhado para atender integralmente às **Seções 4, 5, 6, 9 e 10** do Documento Preliminar, já preparado para expansão comercial (SaaS) e sincronização offline (UUIDs gerados no cliente).

## Diagrama Entidade-Relacionamento (Visão Geral)

```mermaid
erDiagram
    organizations ||--o{ organization_members : possui
    organizations ||--o{ tutors : gerencia
    organizations ||--o{ patients : atende
    organizations ||--o{ appointments : agenda
    organizations ||--o{ document_templates : customiza

    profiles ||--o{ organization_members : participa
    profiles ||--o| veterinarians : dados_crmv
    profiles ||--o{ tutors : login_tutor

    tutors ||--o{ patients : responsavel_por
    patients ||--o{ appointments : possui
    patients ||--o{ medical_records : historico
    patients ||--o{ vaccinations : vacinas
    patients ||--o{ endoparasite_controls : vermifugos
    patients ||--o{ ectoparasite_controls : antiparasitarios
    patients ||--o{ attachments : anexos
    patients ||--o{ issued_documents : documentos
    patients ||--o{ tutor_messages : mensagens

    medical_records ||--o{ medical_record_revisions : revisoes_imutaveis
    medical_records ||--o{ prescriptions : prescricoes
    medical_records ||--o{ attachments : anexos_da_consulta
```

---

## Principais Tabelas

### 1. Multi-Tenant, Usuários e Profissionais
- **`organizations`**: `id (uuid)`, `name`, `cnpj_cpf`, `logo_url`, `primary_color`, `phone`, `address`, `plan_code`, `storage_quota_gb`, `created_at`
- **`profiles`**: `id (uuid = auth.users.id)`, `full_name`, `email`, `phone`, `avatar_url`, `created_at`
- **`organization_members`**: `id`, `organization_id`, `profile_id`, `role` (`owner` | `vet` | `assistant` | `reception`), `is_active`, `created_at`
- **`veterinarians`**: `profile_id`, `organization_id`, `crmv_number`, `crmv_uf`, `specialty`, `signature_storage_key`, `stamp_text`

### 2. Tutores e Pacientes (Seções 4.2 e 4.3)
- **`tutors`**:
  - `id (uuid)`, `organization_id`, `profile_id (uuid nullable — vinculado quando o tutor ativa o App do Tutor)`
  - `full_name`, `cpf`, `phone`, `whatsapp`, `email`
  - `address_street`, `address_number`, `address_complement`, `neighborhood`, `cep`, `city`, `state`
  - `notes`, `created_at`, `updated_at`, `deleted_at`
- **`patients`**:
  - `id (uuid)`, `organization_id`, `tutor_id`
  - `name`, `species` (`canine`, `feline`, `avian`, `exotic`, `equine`, `other`), `breed`, `sex` (`male`, `female`, `unknown`)
  - `birth_date`, `estimated_age_months`, `weight_kg`, `coat_color`, `physical_characteristics`
  - `microchip_number`, `reproductive_status` (`intact`, `neutered`, `spayed`, `unknown`)
  - `allergies`, `preexisting_conditions`, `clinical_notes`, `diet_info`, `general_notes`
  - `photo_storage_key`, `is_active`, `created_at`, `updated_at`

### 3. Prontuário Eletrônico com Edição Controlada (Seção 4.4)
- **`medical_records`**:
  - **Identificação:** `id (uuid)`, `organization_id`, `patient_id`, `tutor_id`, `appointment_id (nullable)`, `veterinarian_id`, `attended_at`, `modality` (`home_visit`, `clinic`, `telemedicine`, `other`), `status` (`draft`, `finalized`)
  - **Anamnese:** `chief_complaint`, `history_present_illness`, `past_medical_history`, `diet_notes`, `vaccination_status_notes`, `deworming_notes`, `ectoparasite_notes`, `additional_anamnesis`
  - **Exame Físico:** `weight_kg`, `heart_rate_bpm`, `respiratory_rate_mpm`, `temperature_c`, `capillary_refill_sec`, `mucous_membranes`, `hydration_status`, `lymph_nodes`, `abdominal_exam`, `dermatological_exam`, `musculoskeletal_exam`, `other_exam_notes`
  - **Avaliação Clínica:** `suspected_diagnoses`, `confirmed_diagnoses`, `differential_diagnoses`, `exam_interpretation`
  - **Conduta:** `treatment_plan`, `recommendations`, `exam_requests`, `follow_up_needed`, `follow_up_date`
  - **Controle e Visibilidade:** `version (int)`, `visible_to_tutor (bool)`, `finalized_at`, `created_by`, `updated_by`, `created_at`, `updated_at`
- **`medical_record_revisions`** *(Trilha imutável de auditoria clínica)*:
  - `id`, `medical_record_id`, `version_number`, `snapshot_json (jsonb)`, `change_reason`, `edited_by`, `edited_at`
- **`prescriptions`**:
  - `id`, `organization_id`, `medical_record_id`, `patient_id`, `veterinarian_id`, `medication_name`, `dosage`, `route`, `frequency`, `duration`, `instructions`, `created_at`

### 4. Vacinação e Controle Parasitário (Seções 4.6, 4.7 e 4.8)
- **`vaccinations`**:
  - `id`, `organization_id`, `patient_id`, `veterinarian_id`, `medical_record_id (nullable)`
  - `vaccine_name`, `manufacturer`, `batch_number`, `applied_at`, `expires_at`, `dose_label`, `route`, `next_due_at`, `is_booster`, `notes`, `created_at`
- **`endoparasite_controls`**:
  - `id`, `organization_id`, `patient_id`, `veterinarian_id`, `product_name`, `active_ingredient`, `dosage`, `weight_kg_at_admin`, `administered_at`, `next_due_at`, `notes`, `created_at`
- **`ectoparasite_controls`**:
  - `id`, `organization_id`, `patient_id`, `veterinarian_id`, `target_parasites (text[])`, `product_name`, `active_ingredient`, `weight_kg_at_admin`, `administered_at`, `protection_days`, `next_due_at`, `notes`, `created_at`

### 5. Calendário e Agendamentos (Seção 4.9)
- **`appointments`**:
  - `id`, `organization_id`, `patient_id`, `tutor_id`, `veterinarian_id`, `origin_medical_record_id (nullable)`
  - `appointment_type` (`consultation`, `follow_up`, `vaccination`, `procedure`, `sample_collection`, `monitoring`, `other`)
  - `status` (`scheduled`, `confirmed`, `completed`, `cancelled`, `no_show`)
  - `modality` (`home_visit`, `clinic`, `other`), `visit_address`
  - `starts_at`, `ends_at`, `notes`, `requested_by_tutor (bool)`, `reminder_sent_at`, `created_at`, `updated_at`

### 6. Anexos e Exames (Seção 4.10)
- **`attachments`**:
  - `id`, `organization_id`, `patient_id`, `medical_record_id (nullable)`, `uploaded_by`
  - `category` (`photo`, `lab_pdf`, `hemogram`, `biochemistry`, `report`, `xray`, `ultrasound`, `video`, `prescription`, `other`)
  - `title`, `description`, `captured_at` *(usado para comparação cronológica de fotos)*
  - `storage_provider` (`r2` | `supabase`), `storage_key`, `mime_type`, `size_bytes`, `thumbnail_key`
  - `visible_to_tutor (bool)`, `created_at`

### 7. Emissão de Documentos Veterinários (Seção 5)
- **`document_templates`**:
  - `id`, `organization_id (nullable para templates padrão do sistema)`, `doc_type` *(enum com os 12 tipos da Seção 5)*, `title`, `body_template`, `is_active`, `updated_at`
- **`issued_documents`**:
  - `id`, `organization_id`, `patient_id`, `tutor_id`, `medical_record_id (nullable)`, `veterinarian_id`, `doc_type`, `title`, `rendered_content`, `crmv_snapshot`, `issued_at`, `pdf_storage_key`, `visible_to_tutor (bool)`, `created_at`

### 8. Comunicação do Tutor e Auditoria LGPD (Seções 6.6 e 9)
- **`tutor_messages`**:
  - `id`, `organization_id`, `tutor_id`, `patient_id`, `sender_profile_id`, `sender_role` (`vet` | `tutor`), `body`, `attachment_storage_key (nullable)`, `read_at`, `created_at`
- **`audit_logs`**:
  - `id`, `organization_id`, `actor_id`, `entity_type`, `entity_id`, `action` (`create`, `update`, `view_sensitive`, `export_lgpd`, `share_tutor`), `metadata (jsonb)`, `created_at`

### 9. Linha do Tempo Unificada (Seção 4.5)
Uma `VIEW` (ou função SQL) `patient_timeline` agrega por `patient_id` em ordem cronológica decrescente:
- Consultas (`medical_records`)
- Vacinas (`vaccinations`)
- Vermifugações (`endoparasite_controls`)
- Ectoparasitas (`ectoparasite_controls`)
- Anexos/Exames/Fotos (`attachments`)
- Documentos Emitidos (`issued_documents`)
- Retornos/Agendamentos (`appointments`)

---

## Políticas de Segurança (Row Level Security — RLS)

1. **Veterinário / Equipe:** só acessa registros onde `organization_id` pertence ao seu vínculo ativo em `organization_members`.
2. **Tutor:** só lê registros (`SELECT`) em `patients`, `vaccinations`, `endoparasite_controls`, `ectoparasite_controls`, `appointments` vinculados ao seu `tutor.profile_id = auth.uid()`, e em `medical_records`, `attachments` e `issued_documents` apenas quando `visible_to_tutor = true`.
3. **Integridade:** `medical_record_revisions` e `audit_logs` permitem apenas `INSERT` e `SELECT` (proibido `UPDATE`/`DELETE` para usuários da aplicação).

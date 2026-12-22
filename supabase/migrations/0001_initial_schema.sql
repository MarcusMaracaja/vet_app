-- ============================================================================
-- VetApp — Schema Inicial PostgreSQL / Supabase (Multi-Tenant + RLS + LGPD)
-- Referência: Documento Preliminar v1.0 (Seções 4, 5, 6, 8, 9 e 10)
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. TIPOS ENUMERADOS
-- ----------------------------------------------------------------------------
do $$ begin
  create type org_role as enum ('owner', 'vet', 'assistant', 'reception');
exception when duplicate_object then null; end $$;

do $$ begin
  create type animal_species as enum ('canine', 'feline', 'avian', 'exotic', 'equine', 'bovine', 'other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type animal_sex as enum ('male', 'female', 'unknown');
exception when duplicate_object then null; end $$;

do $$ begin
  create type reproductive_status as enum ('intact', 'neutered', 'spayed', 'unknown');
exception when duplicate_object then null; end $$;

do $$ begin
  create type attendance_modality as enum ('home_visit', 'clinic', 'telemedicine', 'other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type record_status as enum ('draft', 'finalized');
exception when duplicate_object then null; end $$;

do $$ begin
  create type appointment_type as enum (
    'consultation', 'follow_up', 'vaccination', 'procedure',
    'sample_collection', 'monitoring', 'other'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type appointment_status as enum (
    'scheduled', 'confirmed', 'completed', 'cancelled', 'no_show'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type attachment_category as enum (
    'photo', 'lab_pdf', 'hemogram', 'biochemistry', 'report',
    'xray', 'ultrasound', 'video', 'prescription', 'other'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type veterinary_doc_type as enum (
    'health_certificate',
    'vaccination_certificate',
    'prescription',
    'exam_request',
    'procedure_authorization',
    'informed_consent',
    'surgical_authorization',
    'liability_waiver',
    'clinical_report',
    'referral',
    'attendance_declaration',
    'vaccination_card'
  );
exception when duplicate_object then null; end $$;

-- ----------------------------------------------------------------------------
-- 2. FUNÇÃO AUXILIAR DE TIMESTAMPS
-- ----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 3. MULTI-TENANT, PERFIS E VETERINÁRIOS (SEÇÕES 9 E 10)
-- ----------------------------------------------------------------------------
create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  cnpj_cpf text,
  phone text,
  whatsapp text,
  email text,
  address text,
  logo_storage_key text,
  primary_color text default '#0F766E',
  plan_code text not null default 'solo',
  storage_quota_gb integer not null default 25,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key, -- corresponde a auth.users.id no Supabase
  full_name text not null,
  email text,
  phone text,
  avatar_storage_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.organization_members (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  role org_role not null default 'vet',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (organization_id, profile_id)
);

create table if not exists public.veterinarians (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  crmv_number text not null,
  crmv_uf char(2) not null,
  specialty text,
  signature_storage_key text,
  stamp_text text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, profile_id)
);

-- ----------------------------------------------------------------------------
-- 4. TUTORES E PACIENTES (SEÇÕES 4.2 E 4.3)
-- ----------------------------------------------------------------------------
create table if not exists public.tutors (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  profile_id uuid references public.profiles(id) on delete set null, -- login no App do Tutor
  full_name text not null,
  cpf text,
  phone text,
  whatsapp text,
  email text,
  address_street text,
  address_number text,
  address_complement text,
  neighborhood text,
  cep text,
  city text,
  state char(2),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_tutors_org on public.tutors (organization_id);
create index if not exists idx_tutors_profile on public.tutors (profile_id);
create index if not exists idx_tutors_cpf on public.tutors (organization_id, cpf);

create table if not exists public.patients (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  tutor_id uuid not null references public.tutors(id) on delete restrict,
  name text not null,
  species animal_species not null default 'canine',
  breed text,
  sex animal_sex not null default 'unknown',
  birth_date date,
  estimated_age_months integer,
  weight_kg numeric(6,2),
  coat_color text,
  physical_characteristics text,
  microchip_number text,
  reproductive_status reproductive_status not null default 'unknown',
  allergies text,
  preexisting_conditions text,
  clinical_conditions text,
  diet_info text,
  general_notes text,
  photo_storage_key text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_patients_org on public.patients (organization_id);
create index if not exists idx_patients_tutor on public.patients (tutor_id);

-- ----------------------------------------------------------------------------
-- 5. AGENDAMENTOS (SEÇÃO 4.9)
-- ----------------------------------------------------------------------------
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  tutor_id uuid not null references public.tutors(id) on delete cascade,
  veterinarian_id uuid references public.veterinarians(id) on delete set null,
  appointment_type appointment_type not null default 'consultation',
  status appointment_status not null default 'scheduled',
  modality attendance_modality not null default 'home_visit',
  visit_address text,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  notes text,
  requested_by_tutor boolean not null default false,
  reminder_sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint chk_appointments_time check (ends_at > starts_at)
);

create index if not exists idx_appointments_org_starts on public.appointments (organization_id, starts_at);
create index if not exists idx_appointments_patient on public.appointments (patient_id);

-- ----------------------------------------------------------------------------
-- 6. PRONTUÁRIO ELETRÔNICO + REVISÕES IMUTÁVEIS + PRESCRIÇÕES (SEÇÃO 4.4)
-- ----------------------------------------------------------------------------
create table if not exists public.medical_records (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  tutor_id uuid not null references public.tutors(id) on delete restrict,
  appointment_id uuid references public.appointments(id) on delete set null,
  veterinarian_id uuid not null references public.veterinarians(id) on delete restrict,
  attended_at timestamptz not null default now(),
  modality attendance_modality not null default 'home_visit',
  status record_status not null default 'draft',

  -- Anamnese
  chief_complaint text,
  history_present_illness text,
  past_medical_history text,
  diet_notes text,
  vaccination_notes text,
  deworming_notes text,
  ectoparasite_notes text,
  additional_anamnesis text,

  -- Exame físico
  weight_kg numeric(6,2),
  heart_rate_bpm integer,
  respiratory_rate_mpm integer,
  temperature_c numeric(4,1),
  capillary_refill_sec numeric(3,1),
  mucous_membranes text,
  hydration_status text,
  lymph_nodes text,
  abdominal_exam text,
  dermatological_exam text,
  musculoskeletal_exam text,
  other_physical_exam text,

  -- Avaliação clínica
  suspected_diagnoses text,
  confirmed_diagnoses text,
  differential_diagnoses text,
  exam_interpretation text,

  -- Conduta
  treatment_plan text,
  recommendations text,
  exam_requests text,
  follow_up_needed boolean not null default false,
  follow_up_date date,

  -- Controle, auditoria e visibilidade ao tutor
  version integer not null default 1,
  visible_to_tutor boolean not null default false,
  finalized_at timestamptz,
  created_by uuid references public.profiles(id),
  updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_medical_records_patient on public.medical_records (patient_id, attended_at desc);

create table if not exists public.medical_record_revisions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  medical_record_id uuid not null references public.medical_records(id) on delete cascade,
  version_number integer not null,
  snapshot_json jsonb not null,
  change_reason text not null,
  edited_by uuid not null references public.profiles(id),
  edited_at timestamptz not null default now()
);

create index if not exists idx_mr_revisions_record on public.medical_record_revisions (medical_record_id, version_number desc);

create table if not exists public.prescriptions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  medical_record_id uuid not null references public.medical_records(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  veterinarian_id uuid not null references public.veterinarians(id) on delete restrict,
  medication_name text not null,
  dosage text not null,
  route text,
  frequency text,
  duration text,
  instructions text,
  created_at timestamptz not null default now()
);

create index if not exists idx_prescriptions_record on public.prescriptions (medical_record_id);

-- ----------------------------------------------------------------------------
-- 7. VACINAÇÃO E CONTROLE PARASITÁRIO (SEÇÕES 4.6, 4.7 E 4.8)
-- ----------------------------------------------------------------------------
create table if not exists public.vaccinations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  medical_record_id uuid references public.medical_records(id) on delete set null,
  veterinarian_id uuid references public.veterinarians(id) on delete set null,
  vaccine_name text not null,
  manufacturer text,
  batch_number text,
  applied_at date not null,
  expires_at date,
  dose_label text,
  route text,
  next_due_at date,
  is_booster boolean not null default false,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_vaccinations_patient on public.vaccinations (patient_id, applied_at desc);
create index if not exists idx_vaccinations_next_due on public.vaccinations (organization_id, next_due_at);

create table if not exists public.endoparasite_controls (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  veterinarian_id uuid references public.veterinarians(id) on delete set null,
  product_name text not null,
  active_ingredient text,
  dosage text,
  weight_kg_at_admin numeric(6,2),
  administered_at date not null,
  next_due_at date,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists idx_endo_patient on public.endoparasite_controls (patient_id, administered_at desc);
create index if not exists idx_endo_next_due on public.endoparasite_controls (organization_id, next_due_at);

create table if not exists public.ectoparasite_controls (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  veterinarian_id uuid references public.veterinarians(id) on delete set null,
  target_parasites text[] not null default array['pulgas', 'carrapatos'],
  product_name text not null,
  active_ingredient text,
  weight_kg_at_admin numeric(6,2),
  administered_at date not null,
  protection_days integer,
  next_due_at date,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists idx_ecto_patient on public.ectoparasite_controls (patient_id, administered_at desc);
create index if not exists idx_ecto_next_due on public.ectoparasite_controls (organization_id, next_due_at);

-- ----------------------------------------------------------------------------
-- 8. ANEXOS / ARQUIVOS (METADADOS — BINÁRIOS EM OBJECT STORAGE) (SEÇÃO 4.10)
-- ----------------------------------------------------------------------------
create table if not exists public.attachments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  medical_record_id uuid references public.medical_records(id) on delete set null,
  uploaded_by uuid references public.profiles(id),
  category attachment_category not null default 'photo',
  title text not null,
  description text,
  captured_at timestamptz not null default now(),
  storage_provider text not null default 'r2', -- 'r2' | 'supabase'
  storage_key text not null,
  thumbnail_key text,
  mime_type text not null,
  size_bytes bigint not null default 0,
  visible_to_tutor boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_attachments_patient on public.attachments (patient_id, captured_at desc);

-- ----------------------------------------------------------------------------
-- 9. EMISSÃO DE DOCUMENTOS VETERINÁRIOS (SEÇÃO 5)
-- ----------------------------------------------------------------------------
create table if not exists public.document_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references public.organizations(id) on delete cascade, -- NULL = modelo padrão global
  doc_type veterinary_doc_type not null,
  title text not null,
  body_template text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.issued_documents (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  patient_id uuid not null references public.patients(id) on delete cascade,
  tutor_id uuid not null references public.tutors(id) on delete restrict,
  medical_record_id uuid references public.medical_records(id) on delete set null,
  veterinarian_id uuid not null references public.veterinarians(id) on delete restrict,
  doc_type veterinary_doc_type not null,
  title text not null,
  rendered_content text not null,
  crmv_snapshot text not null,
  issued_at timestamptz not null default now(),
  pdf_storage_key text,
  visible_to_tutor boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_issued_docs_patient on public.issued_documents (patient_id, issued_at desc);

-- ----------------------------------------------------------------------------
-- 10. COMUNICAÇÃO DO TUTOR E AUDITORIA LGPD (SEÇÕES 6.6 E 9)
-- ----------------------------------------------------------------------------
create table if not exists public.tutor_messages (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  tutor_id uuid not null references public.tutors(id) on delete cascade,
  patient_id uuid references public.patients(id) on delete set null,
  sender_profile_id uuid not null references public.profiles(id),
  sender_role text not null check (sender_role in ('vet', 'tutor')),
  body text not null,
  attachment_storage_key text,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_tutor_messages_thread on public.tutor_messages (organization_id, tutor_id, created_at desc);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  actor_id uuid references public.profiles(id),
  entity_type text not null,
  entity_id uuid not null,
  action text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_audit_logs_org on public.audit_logs (organization_id, created_at desc);

-- ----------------------------------------------------------------------------
-- 11. VIEW: LINHA DO TEMPO UNIFICADA DO PACIENTE (SEÇÃO 4.5)
-- ----------------------------------------------------------------------------
create or replace view public.patient_timeline as
select
  mr.organization_id,
  mr.patient_id,
  mr.id as event_id,
  'consultation'::text as event_type,
  coalesce(mr.confirmed_diagnoses, mr.chief_complaint, 'Consulta veterinária') as title,
  mr.treatment_plan as summary,
  mr.attended_at as occurred_at,
  mr.visible_to_tutor
from public.medical_records mr
union all
select
  v.organization_id,
  v.patient_id,
  v.id as event_id,
  'vaccination'::text as event_type,
  'Vacina: ' || v.vaccine_name as title,
  coalesce(v.dose_label, '') || case when v.next_due_at is not null then ' | Próxima: ' || to_char(v.next_due_at, 'DD/MM/YYYY') else '' end as summary,
  v.applied_at::timestamptz as occurred_at,
  true as visible_to_tutor
from public.vaccinations v
union all
select
  en.organization_id,
  en.patient_id,
  en.id as event_id,
  'endoparasite'::text as event_type,
  'Vermífugo: ' || en.product_name as title,
  coalesce(en.dosage, '') as summary,
  en.administered_at::timestamptz as occurred_at,
  true as visible_to_tutor
from public.endoparasite_controls en
union all
select
  ec.organization_id,
  ec.patient_id,
  ec.id as event_id,
  'ectoparasite'::text as event_type,
  'Ectoparasiticida: ' || ec.product_name as title,
  array_to_string(ec.target_parasites, ', ') as summary,
  ec.administered_at::timestamptz as occurred_at,
  true as visible_to_tutor
from public.ectoparasite_controls ec
union all
select
  att.organization_id,
  att.patient_id,
  att.id as event_id,
  'attachment'::text as event_type,
  att.title,
  att.description as summary,
  att.captured_at as occurred_at,
  att.visible_to_tutor
from public.attachments att
union all
select
  doc.organization_id,
  doc.patient_id,
  doc.id as event_id,
  'document'::text as event_type,
  doc.title,
  doc.doc_type::text as summary,
  doc.issued_at as occurred_at,
  doc.visible_to_tutor
from public.issued_documents doc;

-- ----------------------------------------------------------------------------
-- 12. TRIGGERS DE UPDATED_AT
-- ----------------------------------------------------------------------------
drop trigger if exists trg_organizations_updated on public.organizations;
create trigger trg_organizations_updated before update on public.organizations
  for each row execute function public.set_updated_at();

drop trigger if exists trg_tutors_updated on public.tutors;
create trigger trg_tutors_updated before update on public.tutors
  for each row execute function public.set_updated_at();

drop trigger if exists trg_patients_updated on public.patients;
create trigger trg_patients_updated before update on public.patients
  for each row execute function public.set_updated_at();

drop trigger if exists trg_appointments_updated on public.appointments;
create trigger trg_appointments_updated before update on public.appointments
  for each row execute function public.set_updated_at();

drop trigger if exists trg_medical_records_updated on public.medical_records;
create trigger trg_medical_records_updated before update on public.medical_records
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- 13. ROW LEVEL SECURITY (RLS) — MULTI-TENANT E ISOLAMENTO DE TUTORES
-- ----------------------------------------------------------------------------
create or replace function public.is_org_member(p_org_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.organization_members om
    where om.organization_id = p_org_id
      and om.profile_id = auth.uid()
      and om.is_active = true
  );
$$;

create or replace function public.is_patient_tutor(p_patient_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.patients p
    join public.tutors t on t.id = p.tutor_id
    where p.id = p_patient_id
      and t.profile_id = auth.uid()
  );
$$;

alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.veterinarians enable row level security;
alter table public.tutors enable row level security;
alter table public.patients enable row level security;
alter table public.appointments enable row level security;
alter table public.medical_records enable row level security;
alter table public.medical_record_revisions enable row level security;
alter table public.prescriptions enable row level security;
alter table public.vaccinations enable row level security;
alter table public.endoparasite_controls enable row level security;
alter table public.ectoparasite_controls enable row level security;
alter table public.attachments enable row level security;
alter table public.document_templates enable row level security;
alter table public.issued_documents enable row level security;
alter table public.tutor_messages enable row level security;
alter table public.audit_logs enable row level security;

-- Políticas para equipe veterinária (acesso completo ao próprio tenant)
create policy "org_members_tutors_all" on public.tutors
  for all using (public.is_org_member(organization_id));

create policy "org_members_patients_all" on public.patients
  for all using (public.is_org_member(organization_id));

create policy "org_members_records_all" on public.medical_records
  for all using (public.is_org_member(organization_id));

create policy "org_members_revisions_read_insert" on public.medical_record_revisions
  for select using (public.is_org_member(organization_id));

create policy "org_members_revisions_insert" on public.medical_record_revisions
  for insert with check (public.is_org_member(organization_id));

create policy "org_members_vaccinations_all" on public.vaccinations
  for all using (public.is_org_member(organization_id));

create policy "org_members_endo_all" on public.endoparasite_controls
  for all using (public.is_org_member(organization_id));

create policy "org_members_ecto_all" on public.ectoparasite_controls
  for all using (public.is_org_member(organization_id));

create policy "org_members_appointments_all" on public.appointments
  for all using (public.is_org_member(organization_id));

create policy "org_members_attachments_all" on public.attachments
  for all using (public.is_org_member(organization_id));

create policy "org_members_docs_all" on public.issued_documents
  for all using (public.is_org_member(organization_id));

create policy "org_members_audit_read" on public.audit_logs
  for select using (public.is_org_member(organization_id));

create policy "org_members_audit_insert" on public.audit_logs
  for insert with check (public.is_org_member(organization_id));

-- Políticas somente-leitura para Tutores (Seção 6)
create policy "tutor_read_own_profile" on public.tutors
  for select using (profile_id = auth.uid());

create policy "tutor_read_own_patients" on public.patients
  for select using (public.is_patient_tutor(id));

create policy "tutor_read_shared_records" on public.medical_records
  for select using (public.is_patient_tutor(patient_id) and visible_to_tutor = true);

create policy "tutor_read_vaccinations" on public.vaccinations
  for select using (public.is_patient_tutor(patient_id));

create policy "tutor_read_endo" on public.endoparasite_controls
  for select using (public.is_patient_tutor(patient_id));

create policy "tutor_read_ecto" on public.ectoparasite_controls
  for select using (public.is_patient_tutor(patient_id));

create policy "tutor_read_shared_attachments" on public.attachments
  for select using (public.is_patient_tutor(patient_id) and visible_to_tutor = true);

create policy "tutor_read_shared_docs" on public.issued_documents
  for select using (public.is_patient_tutor(patient_id) and visible_to_tutor = true);

create policy "tutor_read_appointments" on public.appointments
  for select using (public.is_patient_tutor(patient_id));

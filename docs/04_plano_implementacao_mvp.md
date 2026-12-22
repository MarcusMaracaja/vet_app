# Plano de Implementação — Monorepo Flutter (Etapas 1 a 4)

## Estrutura de Pastas Proposta (`D:\Marcus\Documents\vet_app`)

```text
vet_app/
├── docs/                                # Documentação técnica, requisitos e modelo de dados
├── supabase/                            # Migrations SQL, RLS policies e Edge Functions
│   ├── migrations/
│   └── functions/
├── packages/
│   └── vet_core/                        # Código compartilhado (Web + App Vet + App Tutor)
│       └── lib/
│           ├── theme/                   # Tema claro/escuro e Design System veterinário
│           ├── models/                  # Entidades (Tutor, Patient, MedicalRecord, Vaccine...)
│           ├── services/                # PDF generator (12 modelos), compressão de imagens, sync
│           └── widgets/                 # Timeline, comparador de fotos, badges de alertas
├── apps/
│   ├── vet_pro/                         # Aplicativo do Veterinário (Android, iOS e Web)
│   │   └── lib/
│   │       ├── features/
│   │       │   ├── auth/
│   │       │   ├── dashboard/           # Seção 4.1
│   │       │   ├── schedule/            # Seção 4.9 (Dia/Semana/Mês)
│   │       │   ├── tutors/              # Seção 4.2
│   │       │   ├── patients/            # Seção 4.3 + 4.5 (Linha do Tempo)
│   │       │   ├── medical_records/     # Seção 4.4 (Prontuário + Revisões)
│   │       │   ├── vaccinations/        # Seção 4.6 (Carteira + PDF)
│   │       │   ├── parasites/           # Seções 4.7 e 4.8 (Endo e Ectoparasitas)
│   │       │   ├── documents/           # Seção 5 (12 Documentos + CRMV + Assinatura)
│   │       │   ├── attachments/         # Seção 4.10 (Upload + Comparador de fotos)
│   │       │   └── settings/            # Perfil CRMV, tema claro/escuro, backups/sync
│   │       └── data/local/              # Banco SQLite (Drift) + fila offline
│   └── vet_tutor/                       # Aplicativo do Tutor (Android, iOS e Web)
│       └── lib/features/                # Seção 6 (Pets, Vacinas, Preventivos, Docs, Agenda, Chat)
└── README.md
```

---

## Roadmap por Etapa

### Etapa 1 — Estrutura Principal (MVP Operacional)
- [ ] Configurar ambiente Flutter SDK + projeto base (`vet_pro` + `vet_core`) + tema claro/escuro responsivo (Mobile + Web).
- [ ] Criar schema inicial PostgreSQL + banco local offline (`Drift` / SQLite) para modo domiciliar.
- [ ] Implementar **Dashboard** inicial (resumo do dia, alertas e atalhos rápidos).
- [ ] Implementar **Cadastro de Tutores** (com busca por nome/CPF, WhatsApp direto e lista de pets vinculados).
- [ ] Implementar **Cadastro de Pacientes (Animais)** com todos os campos clínicos da Seção 4.3 + foto de perfil.
- [ ] Implementar **Prontuário Eletrônico Veterinário** (Identificação, Anamnese, Exame Físico estruturado, Avaliação Clínica, Conduta/Prescrição + versionamento/histórico de revisões).
- [ ] Implementar **Linha do Tempo do Paciente** unificada.
- [ ] Implementar **Anexos e Exames** (fotos, PDFs, categorização e **comparação lado a lado de fotos por data**).

### Etapa 2 — Gestão Veterinária Completa
- [ ] Implementar **Calendário e Agendamentos** (visão diária, semanal e mensal, endereço domiciliar, status e retornos vinculados ao prontuário).
- [ ] Implementar **Carteira de Vacinação Digital** + alertas de reforço + exportação em PDF.
- [ ] Implementar **Controle de Endoparasitas** e **Controle de Ectoparasitas** (cálculo automático da próxima data pelo período de proteção).
- [ ] Implementar **Módulo de Emissão dos 12 Documentos Veterinários** (modelos editáveis, auto-fill, CRMV, assinatura digital, exportação PDF, impressão e arquivamento automático no histórico).

### Etapa 3 — Aplicativo Exclusivo do Tutor
- [ ] Criar app `vet_tutor` com autenticação individual e políticas RLS somente-leitura.
- [ ] Perfil dos animais, Carteira de Vacinação e Controle Preventivo.
- [ ] Acesso a Documentos e Exames liberados pelo veterinário.
- [ ] Visualização, confirmação e solicitação de agendamentos.
- [ ] Canal de comunicação (mensagens + envio de fotos) + notificações Push (FCM).

### Etapa 4 — Expansão Comercial (SaaS)
- [ ] Gestão de equipes, múltiplos veterinários e clínicas/hospitais (RBAC).
- [ ] Planos de assinatura mensal e controle de cota de armazenamento.
- [ ] Personalização de marca (white-label nos PDFs e cabeçalhos).
- [ ] Painel LGPD (exportação completa, retenção e auditoria).

---

## Pré-requisitos de Ambiente para Iniciar a Etapa 1

1. Instalar o **Flutter SDK** (estável) na máquina de desenvolvimento e validar `flutter doctor`.
2. Decidir se na Etapa 1 iniciamos com:
   - **Modo Local / Offline primeiro** (app 100% funcional no Chrome/Windows/Android com SQLite local + dados de exemplo, conectando ao Supabase assim que criar a conta); ou
   - **Já conectado ao Supabase** desde o primeiro commit.

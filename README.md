# VetApp — Sistema de Gestão Veterinária (Flutter + Web + Mobile)

Plataforma integrada para médicos-veterinários (com foco inicial em atendimento domiciliar e arquitetura preparada para clínicas, hospitais e modelo SaaS multi-tenant) e aplicativo exclusivo para tutores.

## Documentação do Projeto

| Documento | Conteúdo |
| :--- | :--- |
| [01_documento_preliminar_v1.md](docs/01_documento_preliminar_v1.md) | Documento preliminar original de requisitos e escopo (v1.0). |
| [02_arquitetura_e_avaliacao_tecnica.md](docs/02_arquitetura_e_avaliacao_tecnica.md) | Avaliação técnica completa (Seção 12), arquitetura Flutter + nuvem, estratégia offline-first, segurança/LGPD, estimativa de prazos/custos e comparativo de fornecedores (AWS, GCP, Azure, Supabase, Cloudflare R2). |
| [03_modelo_de_dados.md](docs/03_modelo_de_dados.md) | Modelagem relacional PostgreSQL (Multi-Tenant + RLS), diagrama ER, versionamento imutável de prontuários e linha do tempo clínica. |
| [04_plano_implementacao_mvp.md](docs/04_plano_implementacao_mvp.md) | Estrutura do monorepo Flutter, roadmap detalhado das Etapas 1 a 4 e checklist técnico de execução. |

## Stack Principal Recomendada

- **Frontend Multiplataforma:** Flutter 3.x (Dart) — Android, iOS e Web com código compartilhado (`vet_core`, `app_vet`, `app_tutor`).
- **Offline-First (Domiciliar):** SQLite local via `Drift` + fila de sincronização (`sync_queue`).
- **Backend & Banco de Dados:** Supabase (PostgreSQL 15+, Auth, Row Level Security, Edge Functions, Realtime — região `sa-east-1` São Paulo).
- **Armazenamento de Arquivos (Fotos/PDFs/Exames):** Cloudflare R2 (compatível com S3, **egress gratuito**) ou Supabase Storage na fase inicial.
- **PDFs e Documentos:** Geração vetorial com `pdf` + `printing` (12 modelos veterinários + carteira de vacinação).
- **Notificações Push:** Firebase Cloud Messaging (FCM).

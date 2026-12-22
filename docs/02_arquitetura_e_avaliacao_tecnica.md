# Avaliação Técnica, Arquitetura e Estimativa de Custos

**Projeto:** Sistema de Gestão Veterinária — Web + App Veterinário + App Tutor  
**Tecnologia Definida:** Flutter (Multiplataforma) + PostgreSQL + Object Storage em Nuvem  
**Referência:** Documento Preliminar v1.0 (Seções 8 a 12)

---

## 1. Viabilidade de Desenvolvimento

**Totalmente viável (alta aderência técnica e comercial).**  
Todos os requisitos do documento — prontuário estruturado com histórico de alterações, linha do tempo clínica, 12 documentos veterinários em PDF, comparação de fotos, portal/app do tutor, modo offline para atendimento domiciliar e evolução futura para SaaS multi-clínicas — podem ser construídos de forma incremental, limpa e com excelente custo-benefício usando **Flutter** como base unificada de interface e **PostgreSQL + Object Storage** no backend.

---

## 2. Arquitetura Recomendada

```mermaid
flowchart TB
    subgraph Clients["Clientes Flutter (Monorepo Compartilhado)"]
        VetMob["App Veterinário (Android / iOS)\nOffline-First com SQLite/Drift"]
        VetWeb["Sistema Web Veterinário (Navegador PC)\nFlutter Web Responsivo"]
        TutorApp["App do Tutor (Android / iOS / Web)\nAcesso restrito aos próprios pets"]
    end

    subgraph Shared["Pacote Dart Compartilhado (packages/vet_core)"]
        Core["Modelos, Validações, Design System,\nGerador de PDFs, Regras de Domínio"]
    end

    subgraph Cloud["Backend & Infraestrutura em Nuvem (sa-east-1 São Paulo)"]
        Auth["Autenticação & RBAC\n(Supabase Auth + JWT)"]
        DB[("PostgreSQL Multi-Tenant\nRLS por organization_id e tutor_id")]
        Edge["API / Edge Functions\n(Regras sensíveis, URLs assinadas, webhooks)"]
        Storage[("Object Storage\nCloudflare R2 ou Supabase Storage\nFotos, Exames PDF, Vídeos")]
        Push["Notificações Push\nFirebase Cloud Messaging (FCM)"]
    end

    VetMob --> Core
    VetWeb --> Core
    TutorApp --> Core

    VetMob <-->|Sync Queue / HTTPS| Auth
    VetMob <-->|Sync / REST| DB
    VetWeb <-->|HTTPS / Realtime| DB
    TutorApp <-->|HTTPS / RLS| DB

    Clients -->|Signed URLs + Compressão| Edge
    Edge --> Storage
    Edge --> Push
```

### Decisões arquiteturais estratégicas
1. **Separação estrita entre Banco de Dados e Arquivos (Seção 8):**  
   - **PostgreSQL** armazena apenas dados estruturados, prontuários, auditoria e metadados dos anexos (`storage_key`, tamanho, tipo, categoria).
   - **Object Storage (Cloudflare R2 ou Supabase Storage)** armazena fotos, exames PDF, radiografias, vídeos e documentos emitidos, acessados via **URLs assinadas de curta duração** (proteção contra acesso público indevido).
2. **Monorepo Flutter (`app_vet` + `app_tutor` + `packages/vet_core`):**  
   - Permite reutilizar 100% dos modelos de dados, temas (claro/escuro), carteira de vacinação, visualizador de PDF/fotos e gerador dos 12 documentos entre Mobile e Web, reduzindo custos de manutenção em até 50%.
   - O **App do Veterinário** e o **App do Tutor** ficam em builds separados para as lojas (identidade focada e menor tamanho), compartilhando o núcleo de domínio.
3. **Multi-Tenant desde o Dia 1 (`organization_id`):**  
   - Mesmo começando com 1 médico-veterinário autônomo, todas as tabelas já carregam `organization_id`. Isso evita reescrever o banco na Etapa 4 (SaaS para clínicas e hospitais).

---

## 3. Tecnologias Recomendadas

| Camada | Tecnologia | Motivo da Escolha |
| :--- | :--- | :--- |
| **App Mobile (Vet + Tutor)** | **Flutter 3.x (Dart)** | Código único Android/iOS, desempenho nativo, excelente suporte a câmera, arquivos e offline. |
| **Sistema Web (PC)** | **Flutter Web (layout adaptativo)** | Compartilha toda a lógica e telas do app, adaptando navegação para barra lateral + atalhos no desktop. |
| **Gerenciamento de Estado** | **Riverpod** | Tipado, testável, ótimo para reatividade entre cache local e nuvem. |
| **Navegação** | **GoRouter** | Deep links (Web + Mobile), proteção de rotas por perfil (`vet` vs `tutor`). |
| **Banco Local (Offline)** | **Drift (SQLite)** | Banco relacional completo no celular/desktop para consultas domiciliares sem internet. |
| **Backend & Banco Central** | **Supabase (PostgreSQL + Auth + RLS + Edge Functions)** | PostgreSQL padrão de mercado, Row Level Security nativo, Auth + recuperação de senha prontos e região **São Paulo (`sa-east-1`)**. |
| **Storage de Mídia/PDFs** | **Cloudflare R2** *(ou Supabase Storage até 80 GB)* | Compatível com S3 e **custo zero de egress (download)** — ideal para fotos e exames acessados por veterinários e tutores. |
| **Geração de PDFs (12 docs)** | **`pdf` + `printing` (Dart)** | Gera PDFs vetoriais (receitas, atestados, termos, carteira vacinal) inclusive **offline**, prontos para imprimir ou compartilhar no WhatsApp. |
| **Otimização de Imagens** | **`flutter_image_compress`** | Converte fotos da câmera (2–5 MB) para WebP/JPEG otimizado (~350–500 KB) mantendo nitidez clínica e reduzindo custos em até **64%**. |
| **Notificações Push** | **Firebase Cloud Messaging (FCM)** | Gratuito, confiável para Android/iOS (lembretes de vacinas, retornos, mensagens). |
| **Observabilidade / Erros** | **Sentry** | Rastreamento de falhas em produção (Mobile + Web). |

---

## 4. Integração entre Aplicativo e Sistema Web

- **Fonte única da verdade:** Mobile (Vet), Web (PC) e Mobile (Tutor) conectam-se ao mesmo PostgreSQL centralizado.
- **Sincronização transparente:** Um prontuário aberto no celular durante o atendimento domiciliar aparece automaticamente no navegador do computador (e os documentos marcados como *liberados ao tutor* aparecem instantaneamente no App do Tutor).
- **Observação sobre Flutter Web:** Para um sistema de gestão logado (tipo painel/prontuário), o Flutter Web atende muito bem sem precisar manter um segundo time em React. Caso no futuro o produto comercial precise de páginas públicas otimizadas para SEO (site institucional/agendamento público), essas páginas podem ser servidas separadamente (ex.: landing page estática) mantendo o sistema clínico unificado em Flutter.

---

## 5. Prazo Estimado de Desenvolvimento

Estimativas considerando entrega contínua em sprints de 2 semanas (com testes e validação ao fim de cada etapa):

| Etapa | Escopo Resumido | Prazo Tradicional (1 dev sênior) | Prazo Acelerado (fluxo assistido por IA) |
| :--- | :--- | :---: | :---: |
| **Etapa 1 — Estrutura Principal (MVP)** | Auth, Multi-tenant, Dashboard básico, Tutores, Pacientes, Prontuário com revisões, Linha do Tempo, Anexos + comparação de fotos, base Offline | 6 a 8 semanas | 2 a 4 semanas |
| **Etapa 2 — Gestão Veterinária** | Calendário (dia/semana/mês), Agendamentos e retornos, Carteira de Vacinação + PDF, Endo/Ectoparasitas + alertas, 12 Documentos editáveis com CRMV/assinatura | 6 a 8 semanas | 2 a 4 semanas |
| **Etapa 3 — Aplicativo do Tutor** | App dedicado com login/RLS, Perfil dos pets, Vacinas, Preventivos, Documentos/Exames liberados, Agendamentos, Chat com fotos + Push | 5 a 7 semanas | 2 a 3 semanas |
| **Etapa 4 — Expansão Comercial (SaaS)** | Múltiplos vets/clínicas, RBAC de equipe, Planos/Assinaturas (Stripe/Asaas), Quotas de storage, White-label (logo/cores nos PDFs) | 6 a 8 semanas | 3 a 4 semanas |
| **Total (Etapas 1 a 4)** | **Plataforma completa pronta para comercialização** | **23 a 31 semanas (~6–7 meses)** | **9 a 15 semanas (~2,5–3,5 meses)** |

---

## 6. Orçamento Estimado por Etapa (Referência de Mercado — Brasil)

> *Nota:* Os valores abaixo representam **faixas de referência de mercado no Brasil** para contratação de desenvolvimento sob medida (freelancer sênior / boutique). Caso o desenvolvimento seja conduzido internamente com apoio de IA (como estamos fazendo neste projeto), o custo limita-se ao tempo dedicado + infraestrutura em nuvem + taxas das lojas.

| Etapa | Faixa de Mercado (R$) | Entregável Principal |
| :--- | :---: | :--- |
| **Etapa 1 — Estrutura Principal** | R$ 22.000 – R$ 35.000 | Prontuário completo + Tutores/Pets + Timeline + Anexos + Base Offline |
| **Etapa 2 — Gestão Veterinária** | R$ 22.000 – R$ 35.000 | Agenda + Vacinas + Parasitas + Emissão dos 12 Documentos em PDF |
| **Etapa 3 — Aplicativo do Tutor** | R$ 18.000 – R$ 28.000 | App Tutor (Android/iOS) + Notificações + Canal de comunicação |
| **Etapa 4 — Expansão SaaS** | R$ 24.000 – R$ 40.000 | Multi-clínicas, equipes, cobrança recorrente e personalização visual |
| **Total Estimado (Mercado)** | **R$ 86.000 – R$ 138.000** | Ecossistema completo (Web + App Vet + App Tutor + SaaS) |

---

## 7 e 8. Projeção de Armazenamento, Custos Mensais e Comparativo de Fornecedores

### 8.1 Premissas de Volume (conforme Seção 8.1 do Documento)
- **Por paciente (cenário bruto):** 10 fotos × 2 MB (20 MB) + 5 PDFs × 1 MB (5 MB) = **25 MB/paciente**.
- **Por paciente (com compressão inteligente de fotos p/ ~400 KB WebP/JPEG):** 4 MB fotos + 5 MB PDFs = **9 MB/paciente** *(economia de 64%)*.
- **Banco de dados estruturado (PostgreSQL + índices + auditoria):** ~0,5 MB/paciente.
- **Vídeos (não incluídos no cálculo base):** recomenda-se limite inicial de duração/resolução (ex.: até 30s / 720p, ~15–25 MB) e controle por cota de plano.

### 8.2 Simulação de Volume e Custo Mensal (Arquitetura Recomendada: Supabase + Cloudflare R2)

*Valores em dólar americano (USD/mês), referência de tabela pública vigente (Supabase Pro = \$25/mês com 8 GB DB, 100 GB Storage interno e 250 GB egress; Cloudflare R2 = 10 GB grátis + \$0,0185/GB-mês e **\$0 de egress**; Cloudflare Pages + FCM = \$0).*

| Escala (Pacientes) | Arquivos (Bruto 25 MB/pac) | Arquivos (Otimizado 9 MB/pac) | Banco PostgreSQL | Transferência (Egress est.) | Banco + Auth (Supabase) | Storage + Egress (R2) | Web + Push + E-mail | **Total Estimado / mês** |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **100** | 2,5 GB | 0,9 GB | ~0,05 GB | ~10 GB | \$25 *(ou \$0 em dev)* | \$0,00 | \$0 | **\$25** *(~R\$ 140)* |
| **500** | 12,5 GB | 4,5 GB | ~0,25 GB | ~35 GB | \$25 | \$0,10 | \$0 | **\$25 – \$26** *(~R\$ 145)* |
| **1.000** | 25 GB | 9 GB | ~0,50 GB | ~75 GB | \$25 | \$0,40 | \$0 | **\$26 – \$30** *(~R\$ 155)* |
| **5.000** | 125 GB | 45 GB | ~2,5 GB | ~250 GB | \$30 – \$55 *(Small/Med)* | \$2,60 | \$0 – \$20 | **\$35 – \$80** *(~R\$ 200–450)* |
| **10.000** | 250 GB | 90 GB | ~5,0 GB | ~500 GB | \$45 – \$75 *(+PITR opc. \$100)* | \$5,50 | \$20 | **\$70 – \$105** *(padrão)* / **\$170 – \$210** *(c/ PITR)* |

> **Destaque financeiro:** Com 10.000 pacientes (250 GB de fotos/PDFs e ~500 GB/mês de visualizações), armazenar os arquivos no **Cloudflare R2** custa cerca de **\$5,50/mês**, enquanto provedores que cobram egress (\$0,09/GB) somariam mais de **\$45/mês só em tráfego de saída**.

### 8.3 Comparação de Fornecedores de Nuvem

| Fornecedor | Custo est. (1.000 pac.) | Custo est. (10.000 pac.) | Pontos Fortes | Pontos de Atenção | Veredito |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **Supabase + Cloudflare R2** | **~\$26 – \$30/mês** | **~\$70 – \$105/mês** | PostgreSQL real com RLS, Auth pronto, **\$0 egress** no R2, região SP (`sa-east-1`), menor tempo de desenvolvimento. | Exige configurar URLs assinadas entre Edge Function e R2 (simples de fazer). | **Recomendada (Melhor custo-benefício)** |
| **Supabase (Tudo-em-Um)** | **~\$25/mês** | ~\$90 – \$150/mês | Máxima simplicidade até ~80 GB (já inclui 100 GB storage + 250 GB egress no plano Pro). | Acima de 250 GB de egress paga \$0,09/GB; convém migrar arquivos p/ R2 ao escalar. | **Ótima p/ Etapa 1–2 (migrar mídia p/ R2 depois)** |
| **Google Cloud (Cloud SQL + GCS + Cloud Run + FCM)** | ~\$60 – \$105/mês | ~\$170 – \$300/mês | Excelente sinergia com Flutter/Firebase, região São Paulo (`southamerica-east1`), escala enterprise. | Cloud SQL + API backend custam mais desde o dia 1; egress pago (\$0,08–\$0,12/GB). | Boa opção para escala corporativa futura |
| **AWS (RDS Postgres + S3 + CloudFront + Cognito)** | ~\$65 – \$110/mês | ~\$180 – \$320/mês | Ecossistema mais maduro do mercado, região SP (`sa-east-1`), arquivamento barato (Glacier). | Maior complexidade DevOps, custo fixo inicial maior, egress S3 (\$0,09/GB após 100 GB). | Ideal se o SaaS crescer para grandes redes |
| **Microsoft Azure (Azure Postgres + Blob + Container Apps)** | ~\$65 – \$115/mês | ~\$180 – \$310/mês | Bom custo de Blob (\$0,018/GB) e backup gratuito até 100% do banco; região Brazil South. | Maior curva operacional para MVP; custo inicial mais alto que BaaS. | Indicada apenas se já houver contrato/créditos Azure |

---

## 9. Custos Recorrentes de Manutenção e Operação

Além da hospedagem em nuvem:
- **Apple Developer Program (App Store iOS):** \$99/ano (obrigatório para publicar apps iOS).
- **Google Play Console (Android):** \$25 taxa única.
- **Domínio próprio (`.com.br`):** ~R\$ 40/ano.
- **E-mail transacional (recuperação de senha/notificações):** grátis até ~3.000 e-mails/mês (Resend/SES), depois ~\$10–\$20/mês.
- **Manutenção evolutiva / suporte (se terceirizado):** tipicamente 10% a 20%/ano do valor do projeto ou pacote mensal de horas (atualizações de Flutter, exigências das lojas Apple/Google, correções e melhorias).

---

## 10. Expansão Comercial (SaaS Multi-Tenant)

A arquitetura já nasce preparada para virar produto comercial por assinatura:
- **Isolamento por `organization_id`:** cada veterinário autônomo, clínica ou hospital é uma organização isolada no banco via **Row Level Security (RLS)** do PostgreSQL.
- **Papéis de acesso (RBAC):** `owner` (administrador), `vet` (médico-veterinário com CRMV), `assistant` (auxiliar/técnico), `reception` (recepção/agenda) e `tutor`.
- **Planos por uso:** limite configurável por organização de profissionais ativos, pacientes e cota de armazenamento (ex.: Básico 10 GB, Clínica 100 GB, Hospital 500 GB), controlado via tabela `organization_subscriptions`.
- **Identidade visual personalizada:** cada clínica configura logo, cores, endereço, telefone e rodapé aplicados automaticamente nos 12 modelos de PDF e no App do Tutor.

---

## 11. Estratégia de Segurança, LGPD e Backups

1. **Criptografia:** TLS 1.3 em trânsito (HTTPS obrigatório) e AES-256 em repouso (banco e object storage).
2. **Controle de acesso rigoroso (RLS no banco):** Mesmo que ocorra erro na interface, o banco PostgreSQL bloqueia consultas fora da `organization_id` do veterinário ou fora dos `patients` vinculados ao `tutor_id` autenticado. Tutores têm acesso **somente leitura** a dados clinicamente liberados (`visible_to_tutor = true`).
3. **Integridade do Prontuário (Resolução CFMV / Boas Práticas):**  
   - Nenhuma consulta é apagada definitivamente (uso de *soft delete* apenas para rascunhos não finalizados).
   - Após finalizado, edições geram uma nova entrada imutável em `medical_record_revisions` registrando **snapshot anterior, justificativa, autor (`vet_id` + CRMV) e timestamp**.
4. **Conformidade LGPD:**  
   - Armazenamento preferencial em região **São Paulo (`sa-east-1`)**.
   - Logs de auditoria (`audit_logs`) para visualizações/alterações sensíveis.
   - Exportação dos dados do titular (tutor + pets + histórico em PDF/JSON) e política de retenção clínica (guarda legal de prontuários veterinários conforme normas do CFMV vs. anonimização de dados comerciais).
5. **Backups e Recuperação:**  
   - Backups automáticos diários do PostgreSQL (retenção 7 a 30 dias) e upgrade para **PITR (Point-in-Time Recovery)** ao atingir escala comercial.
   - Versionamento/lifecycle nos buckets de anexos para proteção contra exclusão acidental.

---

## 12. Estratégia Offline-First para Atendimento Domiciliar

Atendimentos domiciliares frequentemente ocorrem em garagens, apartamentos com sinal fraco ou propriedades rurais. Por isso, o App do Veterinário seguirá o padrão **Offline-First**:

1. **Leitura Offline Garantida:** O app sincroniza automaticamente para o banco local **SQLite (`Drift`)** os tutores, pacientes ativos, histórico recente e a agenda da semana.
2. **Atendimento 100% Offline:** Durante a visita sem sinal, o veterinário consegue:
   - Cadastrar novo tutor/paciente;
   - Preencher anamnese, exame físico, diagnóstico e prescrição;
   - Registrar vacinas e antiparasitários;
   - Tirar fotografias clínicas (salvas localmente em fila);
   - **Gerar e compartilhar PDFs** (receita, atestado, carteira vacinal) diretamente do celular!
3. **Sincronização Automática (`sync_queue`):**
   - Cada operação gera um registro com **UUID gerado no cliente (`uuid v7`)** e entra na fila local.
   - Ao detectar retorno de internet (Wi-Fi ou 4G/5G), o serviço de sincronização envia primeiro os dados estruturados e depois os anexos comprimidos, com barra de status clara (*"Sincronizado"* / *"2 itens pendentes"*).
   - **Resolução de conflitos:** Prontuários nunca se sobrescrevem silenciosamente — edições concorrentes viram adendos/revisões versionadas preservando 100% do conteúdo clínico.

# DOCUMENTO PRELIMINAR DE PROJETO

**Sistema de Gestão Veterinária — Plataforma Web e Aplicativo**

- **Versão:** 1.0 — Esboço inicial
- **Status:** Levantamento de requisitos e planejamento
- **Destinatário:** Desenvolvedor / Programador de Sistemas

---

## 1. APRESENTAÇÃO DO PROJETO

Desenvolvimento de um sistema de gestão veterinária integrado, destinado inicialmente a médicos-veterinários que realizam atendimentos domiciliares, com possibilidade de expansão para clínicas e hospitais veterinários.

O objetivo é desenvolver uma plataforma que centralize todas as informações relacionadas aos pacientes, tutores, consultas, prontuários, exames, vacinação, tratamentos, controle de parasitas, agendamentos e emissão de documentos.

O sistema também deverá oferecer uma área exclusiva para os tutores, permitindo que tenham acesso às informações de saúde dos seus animais, documentos, carteira de vacinação e orientações veterinárias.

A proposta é criar uma ferramenta moderna, intuitiva, segura e prática, que facilite o trabalho do médico-veterinário tanto durante os atendimentos quanto na organização administrativa e no acompanhamento dos pacientes.

## 2. OBJETIVOS PRINCIPAIS

- Digitalizar e centralizar os prontuários veterinários.
- Facilitar o atendimento domiciliar.
- Organizar os cadastros de tutores e animais.
- Manter o histórico clínico completo dos pacientes.
- Controlar vacinação e prevenção de doenças parasitárias.
- Organizar consultas, retornos e acompanhamentos.
- Armazenar exames, fotografias e documentos.
- Emitir documentos veterinários digitalmente.
- Aproximar o médico-veterinário dos tutores por meio de um aplicativo.
- Permitir crescimento futuro para utilização por outros profissionais e estabelecimentos veterinários.

## 3. PLATAFORMAS DE FUNCIONAMENTO

A proposta inicial é que o sistema funcione de maneira integrada nas seguintes plataformas:

### 3.1. Aplicativo do veterinário
- Android.
- iOS.

### 3.2. Sistema para computador
- Acesso pelo navegador.
- Compatibilidade com Windows e outros sistemas operacionais que possuam navegador moderno.

### 3.3. Aplicativo do tutor
- Android.
- iOS.
- Acesso individualizado para cada tutor.

**Arquitetura sugerida:** utilizar um banco de dados centralizado e sincronizado entre as plataformas, evitando duplicidade de informações.

## 4. ESTRUTURA E FUNCIONALIDADES DO SISTEMA

### 4.1. Painel principal (Dashboard)
Tela inicial do sistema veterinário, com resumo das atividades:
- Próximos agendamentos.
- Consultas do dia.
- Consultas pendentes.
- Retornos programados.
- Pacientes cadastrados.
- Alertas de vacinação.
- Alertas de vermifugação.
- Acompanhamentos pendentes.
- Atalhos para cadastrar tutor, paciente e iniciar consulta.

### 4.2. Cadastro de tutores
Ficha completa do responsável pelo animal:
- Nome completo, CPF, Telefone, WhatsApp, E-mail, Endereço completo, CEP, Cidade e estado, Observações, Data de cadastro.
- Um mesmo tutor poderá possuir vários animais cadastrados.

### 4.3. Cadastro de animais
Ficha individual para cada paciente:
- Nome do animal, Espécie, Raça, Sexo, Data de nascimento ou idade estimada, Peso, Cor e características físicas, Número de microchip (quando houver), Estado reprodutivo, Histórico de alergias, Doenças preexistentes, Condições clínicas relevantes, Alimentação, Observações gerais, Fotografia de identificação.
- Cada animal deverá estar vinculado ao cadastro de seu tutor.

### 4.4. Prontuário eletrônico veterinário
Cada consulta deverá gerar um registro individual contendo:
- **Identificação:** Paciente, Tutor, Data e horário, Médico-veterinário responsável, Modalidade de atendimento (domiciliar, clínica ou outro).
- **Anamnese:** Queixa principal, Histórico da doença atual, Histórico clínico anterior, Alimentação, Vacinação, Vermifugação, Controle de ectoparasitas, Informações complementares.
- **Exame físico:** Frequência cardíaca, Frequência respiratória, Temperatura, Tempo de preenchimento capilar (TPC), Coloração de mucosas, Hidratação, Linfonodos, Avaliação abdominal, Avaliação dermatológica, Avaliação musculoesquelética, Outros parâmetros e observações.
- **Avaliação clínica:** Suspeitas diagnósticas, Diagnósticos estabelecidos, Diagnósticos diferenciais, Interpretação de exames.
- **Conduta:** Tratamento instituído, Medicamentos prescritos, Dosagem, Via de administração, Frequência, Duração, Recomendações, Solicitação de exames, Necessidade de retorno.

O sistema deverá permitir edição controlada, preservação dos registros anteriores e identificação do profissional responsável por cada anotação.

### 4.5. Histórico clínico do paciente — Linha do Tempo
Linha do tempo consolidada por paciente:
- Consultas realizadas, Diagnósticos, Prescrições, Exames laboratoriais, Vacinas aplicadas, Vermifugações, Tratamentos, Procedimentos, Fotografias, Retornos, Acompanhamentos.

### 4.6. Carteira de vacinação digital
- Nome da vacina, Fabricante, Lote, Data de aplicação, Validade, Dose, Via de administração, Médico-veterinário responsável, Data da próxima dose, Histórico de aplicações, Registro de reforços.
- Geração de carteira de vacinação digital em PDF para o tutor.

### 4.7. Controle de endoparasitas
- Produto utilizado, Princípio ativo, Dosagem, Peso do animal na administração, Data de administração, Próxima administração prevista, Observações, Histórico de tratamentos.

### 4.8. Controle de ectoparasitas
- Controle contra pulgas, carrapatos, ácaros e outros.
- Produto utilizado, Princípio ativo, Data de aplicação/administração, Peso do paciente, Período de proteção informado pelo fabricante, Próxima data prevista, Observações, Alertas e histórico.

### 4.9. Calendário e gerenciamento de agendamentos
- Visualizações: diária, semanal e mensal.
- Criação, edição, cancelamento e remarcação vinculados a tutor e paciente.
- Endereço do atendimento domiciliar, tipo de atendimento, horário de início e término, observações.
- **Tipos:** Consulta, Retorno, Vacinação, Procedimento, Coleta de exames, Acompanhamento, Outros.
- **Status:** Agendado, Confirmado, Realizado, Cancelado, Não compareceu.
- Programação de retornos e lembretes vinculados ao prontuário; futuras notificações automáticas ao tutor.

### 4.10. Anexos de fotografias, exames e documentos
- Vinculação direta à consulta ou ao histórico geral do paciente.
- **Tipos:** Fotografias, Exames PDF, Hemogramas, Bioquímicos, Laudos, Radiografias, Ultrassonografias, Vídeos, Receitas e outros.
- Envio por celular ou computador, visualização de fotos/PDFs, data, descrição, categoria, vinculação ao atendimento e **comparação de fotografias de diferentes datas**.

## 5. EMISSÃO DE DOCUMENTOS VETERINÁRIOS

12 documentos previstos inicialmente:
1. Atestado de saúde animal.
2. Atestado de vacinação.
3. Receita veterinária.
4. Solicitação de exames.
5. Autorização para procedimentos.
6. Termo de consentimento informado.
7. Termo de autorização para procedimentos cirúrgicos.
8. Termo de responsabilidade.
9. Relatório clínico.
10. Encaminhamento veterinário.
11. Declaração de comparecimento.
12. Carteira de vacinação.

Recursos: modelos editáveis, auto-preenchimento de tutor/animal, identificação do veterinário + CRMV, data de emissão, assinatura, exportação em PDF, impressão e arquivamento automático no histórico do paciente.

## 6. APLICATIVO EXCLUSIVO PARA OS TUTORES

Login individual, visualização apenas dos animais vinculados (sem edição do prontuário clínico):
- **6.1 Perfil dos animais:** cadastro, foto, dados básicos e histórico liberado.
- **6.2 Carteira de vacinação:** aplicadas, próximas doses e histórico.
- **6.3 Controle preventivo:** vermifugação e ectoparasitas com próximas datas.
- **6.4 Documentos:** atestados, receitas, exames e relatórios liberados.
- **6.5 Agendamentos:** visualizar, solicitar, confirmar e acompanhar retornos.
- **6.6 Comunicação:** canal com veterinário, dúvidas, envio de fotos e lembretes.

## 7. ORGANIZAÇÃO VISUAL E LAYOUT

Interface moderna, intuitiva, profissional, com tema claro e escuro e acesso rápido no celular durante atendimento domiciliar.
Menu sugerido: Dashboard, Agenda, Tutores, Pacientes, Prontuários, Histórico clínico, Vacinação, Controle parasitário, Documentos, Anexos e exames, Configurações.

## 8. ARMAZENAMENTO, BANCO DE DADOS E CUSTOS

Separação obrigatória entre **banco de dados estruturado** e **object storage em nuvem** para arquivos.
- Referência de volume (1.000 pacientes): 10 fotos (2 MB) + 5 PDFs (1 MB) = 25 MB/paciente = **25 GB**.
- Projeções solicitadas: 100, 500, 1.000, 5.000 e 10.000 pacientes.
- Fornecedores a comparar: AWS, Google Cloud, Microsoft Azure, Supabase e Cloudflare R2.

## 9. SEGURANÇA E PROTEÇÃO DOS DADOS

Autenticação, recuperação de senha, controle de permissões (RBAC), proteção e histórico de alterações do prontuário, criptografia em trânsito e repouso, backups automáticos, isolamento multi-tenant, LGPD, política de retenção e exportação.

## 10. POSSIBILIDADE DE EXPANSÃO COMERCIAL

Arquitetura pronta para SaaS: múltiplos veterinários, clínicas/hospitais, gestão de equipes, níveis de acesso, assinaturas mensais, planos de armazenamento e personalização de identidade visual.

## 11. ETAPAS SUGERIDAS DE DESENVOLVIMENTO

- **Etapa 1 — Estrutura principal:** Banco de dados, Tutores, Animais, Prontuário eletrônico, Histórico clínico, Anexos.
- **Etapa 2 — Gestão veterinária:** Calendário, Agendamentos, Retornos, Carteira de vacinação, Controle parasitário, Emissão de documentos.
- **Etapa 3 — Aplicativo do tutor:** Login, Perfil dos animais, Vacinação, Documentos, Exames, Notificações, Comunicação.
- **Etapa 4 — Expansão:** Equipes, Múltiplos profissionais, Clínicas/hospitais, Planos de assinatura, White-label.

## 12. SOLICITAÇÃO AO DESENVOLVEDOR

Avaliação técnica abrangendo os 12 itens (viabilidade, arquitetura, tecnologias, integração app/web, prazos, orçamento por etapa, hospedagem mensal, armazenamento por volume, manutenção, expansão comercial, segurança/backup e modo offline).

---
tipo: submodulo
status: implementado
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.2
submodulo_nome: Empréstimos
documento_normativo: true
implementacao: ativa
---

# Submódulo 11.2 — Empréstimos

## Módulo pai

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/submodulos/bancos_credito/_index|Submódulos — Módulo 11]]

## Submódulo-base de implementação

- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

Referência: [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]], seção 14.

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/regras/_index|Índice de Regras]]
- [[PAINEL_IP|PAINEL_IP]]

## Regras relacionadas

- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

## Submódulos relacionados

- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]
- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]
- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir as regras de **crédito de curto e médio prazo** para participantes, jogador e NPCs.

Empréstimos são contratos financeiros usados para ampliar caixa no curto/médio prazo, com cobrança mensal, juros, garantias, análise de risco e possibilidade de inadimplência.

---

# Estado atual

Status: **implementado**.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

O sistema atual já permite:

- análise de crédito;
- solicitação de empréstimo;
- aprovação/reprovação;
- criação de contrato;
- entrada do valor no caixa;
- cobrança mensal;
- pagamento de parcelas;
- redução do saldo devedor;
- atraso;
- multa;
- inadimplência;
- bloqueio de crédito;
- quitação.

---

# O que inclui

- Contratos de curto/médio prazo.
- Prazo máximo atual: **36 meses**.
- Amortização pelo sistema **SAC**.
- Análise de crédito por score de **0 a 100**.
- Score baseado em:
  - reputação;
  - renda;
  - patrimônio.
- Garantias de até **60% do valor dos ativos** dados como colateral.
- Limite de **3 empréstimos ativos simultâneos**.
- Taxa de juros conforme faixa de risco:
  - mínimo: **2% ao mês**;
  - máximo: **12% ao mês**.
- Bônus do especialista de crédito:
  - `+10` no score;
  - `-10%` na taxa.
- Cobrança automática de parcelas no ciclo mensal.
- Multa por atraso de **5%**.
- Penalidade de reputação empresarial em caso de atraso/inadimplência.

---

# Regras operacionais

## Contratação

Um empréstimo só pode ser concedido se o participante cumprir os critérios mínimos definidos pelo Banco IP Patrimônio.

A aprovação considera:

- caixa atual;
- renda mensal;
- patrimônio líquido;
- reputação;
- dívidas existentes;
- garantias disponíveis;
- número de empréstimos ativos;
- bloqueio de crédito;
- presença de especialista de crédito.

## Score mínimo

Participantes com score abaixo do limite mínimo não devem receber novo empréstimo.

O score representa a capacidade de crédito do participante e deve ser calculado pelo [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]].

## Limite de contratos ativos

O sistema atual limita a quantidade de empréstimos ativos simultâneos.

Regra atual:

```text
máximo de 3 empréstimos ativos
```

Essa regra evita alavancagem excessiva no MVP.

## Parcelas

As parcelas usam amortização SAC.

Isso significa que:

- a amortização do principal é constante;
- os juros incidem sobre o saldo devedor;
- a parcela tende a diminuir ao longo do tempo;
- o saldo devedor reduz a cada pagamento bem-sucedido.

## Garantias

Empréstimos podem usar ativos como garantia.

A regra atual permite considerar até **60% do valor do ativo** como base de garantia.

Garantias aumentam capacidade de crédito, mas ainda não possuem execução completa.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]

## Cobrança

A cobrança ocorre no ciclo mensal.

Se houver caixa suficiente:

- a parcela é paga;
- o saldo devedor diminui;
- o contrato avança um mês;
- o histórico do contrato é atualizado;
- o evento de pagamento pode ser emitido.

Se não houver caixa suficiente:

- a parcela é marcada como atrasada;
- multa é aplicada;
- reputação pode ser afetada;
- o contrato acumula atraso;
- inadimplência prolongada pode escalar para cobrança mais severa;
- crédito pode ser bloqueado.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações ativas

## Núcleo

O empréstimo se integra ao ciclo mensal do Núcleo.

Integrações principais:

- cobrança mensal;
- emissão de eventos;
- autosave;
- atualização de caixa e dívidas;
- integração com fechamento econômico.

Relacionado:

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## Participantes

Empréstimos afetam:

- caixa;
- dívida;
- patrimônio líquido;
- reputação;
- transações;
- restrições;
- capacidade de crédito.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## NPCs

NPCs podem ter empréstimos processados pelas mesmas regras-base do jogador.

A personalidade pode alterar a disposição para contrair dívida, assumir risco ou buscar alavancagem, mas não deve permitir ignorar regras financeiras.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Profissionais

O profissional `especialista_credito` afeta empréstimos com:

- bônus de aprovação;
- aumento de score;
- redução de juros.

Regra atual:

- `+10` no score;
- `-10%` na taxa.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

## EventBus e notificações

Eventos de empréstimo são publicados no `EventBus` e podem gerar notificações.

Eventos relacionados:

- `loan_granted`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_paid_off`;
- `loan_defaulted`;
- `loan_late_fee_applied`;
- `monthly_collection_processed`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]

## Gazeta

Eventos de empréstimo podem futuramente virar notícias quando forem relevantes.

Exemplos:

- grande empréstimo aprovado;
- inadimplência de empresário importante;
- bloqueio de crédito;
- execução de garantia;
- leilão forçado por dívida.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|Godot — credit_rules.csv]]
- [[data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra parâmetros de balanceamento de crédito, como:

- score mínimo;
- juros por risco;
- limite sem garantia;
- limite por garantia;
- prazo máximo;
- multa por atraso;
- limite de contratos ativos;
- bônus de especialista.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura esperada:

- análise de crédito;
- aprovação de empréstimo;
- reprovação por score;
- limite de empréstimos ativos;
- cálculo de juros;
- cálculo de parcela SAC;
- pagamento de parcela;
- redução de saldo devedor;
- atraso;
- multa;
- inadimplência;
- quitação;
- integração com participante;
- integração com reputação;
- integração com profissional de crédito.

---

# Pendências futuras

- Refinar limites por nível do participante.
- Diferenciar tipos de empréstimo:
  - pessoal;
  - empresarial;
  - patrimonial;
  - emergencial.
- Criar simulação de empréstimo na UI.
- Criar painel de contratos.
- Criar painel de análise de risco.
- Criar histórico visual de pagamentos.
- Criar pagamento antecipado.
- Criar quitação manual.
- Integrar renegociação.
- Integrar refinanciamento.
- Integrar execução de garantia em caso de inadimplência prolongada.
- Integrar leilões forçados por inadimplência prolongada.
- Integrar manchetes na Gazeta para grandes inadimplências.
- Refinar comportamento de NPCs conforme personalidade.
- Balancear juros, prazos, score mínimo e limites por nível.
- Integrar restrições financeiras com reputação institucional.

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/interface|Módulo 22 — Interface]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]

---

# Critério de conclusão

Status atual: **implementado conforme critérios mínimos do MVP**.

Critérios atendidos:

- regra executável;
- análise de crédito;
- aprovação/reprovação;
- criação de contrato;
- efeito econômico claro;
- entrada de valor no caixa;
- dívida persistente no participante;
- cobrança mensal;
- pagamento de parcelas;
- atraso;
- multa;
- inadimplência;
- quitação;
- integração com participantes;
- integração com NPCs;
- integração com profissionais;
- integração mínima com eventos/notificações;
- documentação atualizada;
- testes automatizados.

Critérios futuros para versão completa:

- execução de garantia;
- leilão forçado;
- painel dedicado de crédito além do painel bancário genérico atual;
- simulação de empréstimo;
- pagamento antecipado;
- renegociação;
- refinanciamento;
- histórico financeiro detalhado;
- Gazeta com eventos de dívida;
- IA de crédito mais sofisticada para NPCs.

---

# Status

| Área | Status |
|---|---|
| Empréstimos | Implementado |
| Análise de crédito | Implementado |
| Score de crédito | Implementado |
| Limite de contratos ativos | Implementado |
| Juros por faixa de risco | Implementado |
| Contrato persistente | Implementado |
| Amortização SAC | Implementado |
| Entrada do valor no caixa | Implementado |
| Cobrança mensal | Implementado |
| Pagamento de parcela | Implementado |
| Redução de saldo devedor | Implementado |
| Multa por atraso | Implementado |
| Inadimplência | Implementado |
| Bloqueio de crédito | Implementado |
| Quitação | Implementado |
| Especialista de crédito | Implementado |
| Garantias básicas | Parcial funcional |
| Integração com NPCs | Parcial funcional |
| Integração com EventBus | Parcial funcional |
| Integração com notificações | Parcial funcional |
| Visibilidade no BankPanel genérico | Implementado |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| UI dedicada de crédito | Pendente |
| Gazeta de dívida | Pendente/parcial |

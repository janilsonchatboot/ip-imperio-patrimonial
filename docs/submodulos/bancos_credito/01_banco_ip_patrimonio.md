---
tipo: submodulo
status: implementado
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.1
submodulo_nome: Banco IP Patrimônio
documento_normativo: true
implementacao: ativa
---

# Submódulo 11.1 — Banco IP Patrimônio

## Módulo pai

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/submodulos/bancos_credito/_index|Submódulos — Módulo 11]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]

Referência: Documento mestre, seção 14.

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

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]
- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]
- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir a instituição central de crédito patrimonial do jogo: o **Banco IP Patrimônio**.

O Banco IP Patrimônio é responsável por operar:

- análise de crédito;
- empréstimos;
- financiamentos;
- garantias;
- contratos;
- parcelas;
- cobrança;
- inadimplência;
- penalidades financeiras;
- integração com reputação;
- integração com profissionais;
- integração com NPCs;
- integração com notificações;
- integração futura com execução de garantias;
- integração futura com leilões forçados.

---

# Estado atual

Status: **implementado como sistema ativo**.

Implementação técnica:

- módulo `RefCounted` estático;
- processador central: [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]];
- regras de balanceamento em CSV;
- testes GUT cobrindo análise, contratos, parcelas e cobrança;
- integração mensal com [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]];
- integração com jogador e NPCs;
- integração parcial com eventos e notificações.
- `BankProcessor` retorna payloads de eventos de cobrança para o `GameState` emitir, preservando o processador sem dependência direta de `EventBus`.

---

# Arquivos criados

| Arquivo | Descrição |
|---|---|
| [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]] | Módulo principal — análise de crédito, contratos, parcelas SAC e cobrança |
| [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|credit_rules.csv]] | Regras de juros, limites, garantias, prazos e penalidades |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]] | Testes unitários de análise, empréstimo, financiamento, parcelas e cobrança |

> Observação: manter o total da suíte sincronizado com [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]].

---

# Estruturas implementadas

## Empréstimos

- Curto e médio prazo.
- Contrato persistente.
- Amortização SAC.
- Análise de crédito.
- Score mínimo.
- Garantias.
- Aprovação por risco.
- Juros conforme faixa de risco.
- Cobrança mensal.
- Multa por atraso.
- Quitação de contrato.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

- Financiamento imobiliário.
- Entrada mínima.
- Prazo longo.
- Contrato persistente.
- Amortização SAC.
- Taxa anual convertida para taxa mensal.
- Garantia pelo próprio ativo financiado.
- Cobrança mensal.
- Quitação de contrato.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Análise de risco

Score de **0 a 100**, baseado em:

- reputação: 30%;
- renda mensal: 40%;
- patrimônio líquido: 30%.

A análise também considera:

- bloqueio de crédito;
- inadimplência;
- contratos ativos;
- garantias;
- especialista de crédito.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]

## Garantias

Regras atuais:

- empréstimos: até 60% do valor do ativo;
- financiamentos: até 80% do valor do ativo;
- sem garantia: limite patrimonial reduzido.

Garantias já influenciam análise e limite de crédito.

Ainda falta:

- travamento real da garantia;
- impedimento de venda do ativo garantido;
- execução da garantia;
- leilão forçado.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]

## Cobrança mensal

Sistema atual:

- parcelas SAC;
- pagamento mensal;
- redução do saldo devedor;
- incremento de meses pagos;
- identificação de atraso;
- multa por atraso;
- penalidade reputacional;
- inadimplência;
- bloqueio de crédito;
- quitação.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]

## Especialista de crédito

Profissional integrado:

- `especialista_credito`;
- bônus de +10 no score;
- redução de 10% nos juros.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

---

# Integrações ativas

## Núcleo

- Integração com `advance_day()`.
- Processa cobrança mensal no fechamento mensal.
- Monta payloads de eventos bancários para emissão pelo `GameState`.
- Participa do ciclo econômico.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

## Participantes

Usa métodos econômicos de participante:

- `add_debt()`;
- `spend_cash()`;
- `record_transaction()`;
- `adjust_reputation()`;
- `add_restriction()`.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]

## NPCs

- Cobrança processada para participantes no ciclo mensal.
- NPCs devem seguir as mesmas regras-base do jogador.
- Personalidade pode alterar tolerância a risco, dívida e inadimplência, mas não ignora regras.
- NPCs podem futuramente tomar crédito estrategicamente para disputar ativos, construir e alavancar patrimônio.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## EventBus

Eventos ativos ou esperados:

- `loan_granted`;
- `financing_granted`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_paid_off`;
- `loan_defaulted`;
- `loan_late_fee_applied`;
- `credit_analysis_completed`;
- `monthly_collection_processed`.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

## NotificationManager

Notificações esperadas para:

- crédito aprovado;
- crédito recusado;
- financiamento aprovado;
- parcela paga;
- parcela atrasada;
- contrato quitado;
- multa aplicada;
- inadimplência;
- bloqueio de crédito.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

Relacionado:

- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]

## GameState

API pública atual:

- `request_loan()`;
- `request_financing()`;
- `analyze_credit()`;
- `get_player_active_loans()`;
- `get_player_total_debt()`;
- `get_player_complete_financial_summary()`.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## Profissionais

- `especialista_credito` possui bônus real de aprovação e redução de juros.
- Profissionais futuros podem melhorar renegociação, reduzir risco ou evitar inadimplência.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/submodulos/profissionais/_index|Submódulos — Profissionais]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra parâmetros de balanceamento bancário, como:

- score mínimo;
- juros por risco;
- limite por garantia;
- limite sem garantia;
- prazo máximo;
- entrada mínima;
- multa por atraso;
- limite de contratos ativos;
- bônus de especialista.

---

# Eventos bancários

## Eventos atuais ou esperados

| Evento | Uso |
|---|---|
| `credit_analysis_completed` | Resultado da análise de crédito |
| `loan_granted` | Empréstimo aprovado e contrato criado |
| `financing_granted` | Financiamento aprovado e contrato criado |
| `loan_installment_paid` | Parcela paga |
| `loan_installment_missed` | Parcela não paga |
| `loan_late_fee_applied` | Multa de atraso aplicada |
| `loan_paid_off` | Contrato quitado |
| `loan_defaulted` | Contrato entrou em inadimplência grave |
| `monthly_collection_processed` | Cobrança mensal processada |

## Eventos futuros

| Evento | Uso |
|---|---|
| `guarantee_locked` | Garantia travada em contrato |
| `guarantee_released` | Garantia liberada após quitação |
| `guarantee_foreclosed` | Garantia executada |
| `forced_auction_started` | Leilão forçado iniciado |
| `debt_renegotiated` | Dívida renegociada |
| `credit_blocked` | Crédito bloqueado |
| `credit_restored` | Crédito restaurado |

---

# Regras consolidadas

## Banco IP Patrimônio

O Banco IP Patrimônio é a instituição central de crédito do MVP.

Ele deve:

- analisar risco;
- aprovar ou recusar crédito;
- criar contratos;
- cobrar parcelas;
- registrar inadimplência;
- aplicar penalidades;
- afetar reputação;
- interagir com garantias;
- preservar contratos no save/load.

## Contratos

Todo crédito aprovado deve gerar contrato persistente.

Um contrato deve registrar:

- `contract_id`;
- tipo;
- status;
- participante tomador;
- valor original;
- saldo devedor;
- taxa de juros;
- prazo;
- meses pagos;
- meses em atraso;
- parcela;
- garantias;
- histórico de pagamento.

## Inadimplência

A inadimplência deve gerar consequências graduais:

1. parcela não paga;
2. multa por atraso;
3. queda de reputação;
4. aumento de risco;
5. bloqueio de crédito;
6. execução futura de garantia;
7. leilão forçado futuro;
8. possível notícia na Gazeta.

## Jogador e NPCs

Jogador e NPCs devem seguir as mesmas regras-base.

Diferenças podem existir por:

- personalidade;
- perfil de risco;
- reputação;
- nível;
- patrimônio;
- renda;
- profissionais;
- contexto estratégico.

---

# Pendências

- Evoluir o painel bancário genérico (`BankPanel.tscn` + `BackendModulePanel`) para uma UI bancária dedicada.
- Criar painel de solicitação de crédito.
- Criar painel de contratos ativos.
- Criar visualização de parcelas.
- Criar visualização de score.
- Criar histórico de pagamentos.
- Criar pagamento antecipado.
- Criar quitação manual.
- Criar renegociação de dívida.
- Criar refinanciamento.
- Travar garantias enquanto contrato estiver ativo.
- Impedir venda de ativo dado como garantia.
- Liberar garantia após quitação.
- Executar garantia em inadimplência grave.
- Integrar execução de garantia com leilão forçado.
- Criar notificações específicas para vencimento e atraso.
- Criar notícias da Gazeta para grandes créditos e inadimplência relevante.
- Melhorar integração de crédito com governança e reputação.
- Criar testes para execução futura de garantias quando implementada.

---

# Critério de conclusão

Este submódulo estará completo quando o Banco IP Patrimônio permitir, de forma integrada:

- análise de crédito;
- empréstimos;
- financiamentos;
- contratos persistentes;
- score;
- risco;
- juros;
- garantias;
- cobrança;
- atraso;
- multa;
- inadimplência;
- bloqueio de crédito;
- quitação;
- execução de garantia;
- leilão forçado;
- renegociação;
- refinanciamento;
- integração com NPCs;
- integração com profissionais;
- integração com reputação;
- integração com governança;
- integração com notificações;
- integração com Gazeta;
- UI bancária;
- save/load consistente;
- testes automatizados.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| Banco IP Patrimônio | Implementado |
| `BankProcessor` | Implementado |
| `credit_rules.csv` | Implementado |
| Análise de crédito | Implementado |
| Score de crédito | Implementado |
| Faixas de risco | Implementado |
| Juros por risco | Implementado |
| Empréstimos | Implementado |
| Financiamentos | Implementado |
| Contratos persistentes | Implementado |
| Amortização SAC | Implementado |
| Pagamento de parcela | Implementado |
| Redução de saldo devedor | Implementado |
| Quitação | Implementado |
| Cobrança mensal | Implementado |
| Multa por atraso | Implementado |
| Inadimplência | Implementado |
| Bloqueio de crédito | Implementado |
| Penalidade de reputação | Parcial funcional |
| Garantias afetando limite | Parcial funcional |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| Painel bancário genérico | Implementado |
| UI bancária dedicada | Pendente |
| Gazeta bancária | Pendente/parcial |

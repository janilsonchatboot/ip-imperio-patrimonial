---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.7
submodulo_nome: Cobrança
documento_normativo: true
implementacao: ativa_mvp
---

# Submódulo 11.7 — Cobrança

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
- [[docs/regras/regras_populacao_demanda|Regras de População e Demanda]]

## Submódulos relacionados

- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]
- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]
- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]
- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

---

# Objetivo

Definir as regras de **cobrança de contratos financeiros**, incluindo:

- parcelas;
- pagamento mensal;
- atraso;
- multa;
- inadimplência;
- penalidade de reputação;
- restrição de crédito;
- execução futura de garantias;
- leilão forçado futuro.

A cobrança transforma contratos de crédito em obrigações econômicas reais dentro do ciclo mensal do jogo.

---

# Estado atual

Status: **parcial funcional / MVP implementado**.

## Já implementado

- Cobrança mensal de parcelas.
- Pagamento automático quando há caixa suficiente.
- Registro de parcela paga.
- Redução de saldo devedor.
- Detecção de parcela não paga.
- Aplicação de multa por atraso.
- Penalidade de reputação.
- Escalada de inadimplência.
- Eventos via `EventBus`, emitidos pelo `GameState`.
- Payloads de eventos de cobrança montados por `BankProcessor.build_collection_events()`.
- Notificações via `NotificationManager`.
- Processamento para jogador e NPCs.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

## Ainda pendente

- Execução real de garantias.
- Leilão forçado por inadimplência prolongada.
- Painel específico de cobrança.
- Renegociação de dívida.
- Refinanciamento.
- Pagamento antecipado.
- Quitação manual.
- Gazeta para grandes inadimplências ou execuções.

---

# Regras implementadas

## Cobrança mensal

A cobrança acontece no ciclo mensal.

O sistema verifica contratos ativos e tenta cobrar a parcela devida.

Se o participante tiver caixa suficiente:

- a parcela é debitada;
- o saldo devedor diminui;
- o número de meses pagos aumenta;
- o evento de parcela paga é emitido;
- o contrato pode ser quitado se o saldo chegar a zero.

Se o participante não tiver caixa suficiente:

- a parcela é marcada como não paga;
- multa por atraso é aplicada;
- reputação pode ser reduzida;
- inadimplência pode escalar;
- eventos de atraso/inadimplência são emitidos.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]
- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]

## Fronteira técnica

`BankProcessor.process_monthly_collection()` calcula a cobrança, atualiza o participante e devolve o resultado financeiro.

`BankProcessor.build_collection_events()` transforma esse resultado em payloads de evento.

`BankFlowProcessor.process_monthly_credit_collection()` aplica a cobrança mensal no jogador e nos NPCs, agrega participantes atualizados e devolve os eventos prontos.

O `GameState` permanece responsável por guardar o estado retornado e emitir os eventos no `EventBus`, preservando seu papel de orquestrador fino.

---

# Multa por atraso

Regra atual:

```text
multa por atraso = 5%
```

A multa aumenta o custo da inadimplência e cria pressão econômica sobre o participante.

A multa deve ser aplicada quando a parcela mensal não puder ser paga.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

---

# Inadimplência

A inadimplência ocorre quando o participante deixa de pagar parcelas por falta de caixa ou por bloqueios financeiros.

Consequências atuais:

- multa;
- penalidade de reputação;
- piora no score de crédito;
- possível restrição financeira;
- bloqueio de crédito;
- risco de escalada legal após atraso prolongado.

Regra já documentada no sistema bancário:

```text
mais de 3 meses de inadimplência podem escalar para cobrança severa/legal
```

Relacionado:

- [[docs/modulos/reputacao|Módulo 19 — Reputação]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

---

# Quitação

Quando o contrato é pago integralmente:

- o saldo devedor chega a zero;
- o contrato é marcado como quitado;
- evento de quitação é emitido;
- a dívida deixa de pesar sobre o participante;
- garantias devem futuramente ser liberadas.

Evento relacionado:

- `loan_paid_off`

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

---

# Eventos relacionados

## Eventos ativos no fluxo de cobrança

- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_paid_off`;
- `loan_defaulted`;
- `loan_late_fee_applied`;
- `monthly_collection_processed`.

## Eventos relacionados ao contrato

- `loan_granted`;
- `financing_granted`;
- `credit_analysis_completed`.

## Eventos futuros

- `debt_renegotiated`;
- `debt_refinanced`;
- `credit_blocked`;
- `credit_restored`;
- `guarantee_foreclosed`;
- `forced_auction_started`;
- `debt_partially_settled_by_guarantee`;
- `debt_fully_settled_by_guarantee`.

Arquivos relacionados:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Execução de garantias

## Estado atual

Execução de garantia: **pendente**.

No MVP atual, as garantias já influenciam aprovação e limite de crédito, mas ainda não são executadas automaticamente em caso de inadimplência prolongada.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Regra futura

Em caso de inadimplência prolongada, o sistema deve poder:

1. identificar contrato em atraso grave;
2. emitir aviso de cobrança;
3. aplicar multa e penalidade reputacional;
4. bloquear novo crédito;
5. executar garantia;
6. mover ativo para leilão forçado;
7. usar valor arrecadado para reduzir ou quitar saldo devedor;
8. registrar consequência em notificações e Gazeta.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta Patrimonial]]

---

# Leilão forçado

## Estado atual

Leilão forçado: **pendente**.

O leilão forçado será a etapa de liquidação patrimonial em casos graves de inadimplência, execução de garantia, falência ou penalidade.

## Regra futura

Um leilão forçado poderá ocorrer quando:

- contrato ficar inadimplente por período crítico;
- garantia for executada;
- participante não renegociar;
- participante não tiver caixa para regularizar;
- penalidade legal exigir liquidação de ativo.

Relacionado:

- [[docs/submodulos/leiloes/03_leilao_forcado|Leilão Forçado]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]

---

# Regras operacionais

## Ordem de cobrança

A ordem inicial sugerida para cobrança mensal:

1. verificar contratos ativos;
2. calcular parcela devida;
3. verificar caixa disponível;
4. debitar parcela se possível;
5. atualizar saldo devedor;
6. registrar transação;
7. emitir evento de pagamento;
8. se não houver caixa, registrar atraso;
9. aplicar multa;
10. ajustar reputação;
11. verificar quantidade de meses em atraso;
12. se atraso for grave, marcar inadimplência;
13. se inadimplência for grave, bloquear crédito;
14. futuramente, iniciar execução de garantia;
15. futuramente, iniciar leilão forçado;
16. emitir evento consolidado de cobrança mensal.

## Pagamento bem-sucedido

Quando a cobrança é bem-sucedida:

```text
caixa -= parcela
saldo_devedor -= amortizacao
meses_pagos += 1
meses_em_atraso pode ser reduzido ou zerado conforme regra
evento loan_installment_paid é emitido
```

Se o saldo devedor chegar a zero:

```text
status = paid
evento loan_paid_off é emitido
```

## Parcela não paga

Quando não há caixa suficiente:

```text
meses_em_atraso += 1
multa é aplicada
reputação pode cair
evento loan_installment_missed é emitido
```

Se o atraso ultrapassar limite crítico:

```text
status = defaulted
restrição credit_blocked pode ser aplicada
evento loan_defaulted é emitido
```

---

# Renegociação

Status: **pendente**.

Renegociação deve permitir ajustar contratos em dificuldade antes da execução de garantia.

Possibilidades futuras:

- alongar prazo;
- reduzir parcela;
- aumentar juros;
- exigir garantia adicional;
- capitalizar atraso;
- cobrar taxa de renegociação;
- exigir pagamento inicial;
- evitar execução de garantia.

## Regra futura

A renegociação deve depender de:

- reputação;
- histórico de atraso;
- garantia disponível;
- valor da dívida;
- renda mensal;
- patrimônio;
- especialista de crédito;
- risco institucional;
- perfil do participante.

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]

---

# Refinanciamento

Status: **pendente**.

Refinanciamento deve permitir substituir um contrato antigo por novo contrato.

Possibilidades futuras:

- reduzir parcela mensal;
- aumentar prazo;
- trocar garantia;
- consolidar dívidas;
- liberar caixa no curto prazo;
- aumentar custo total no longo prazo.

## Risco

Refinanciamento deve ser útil, mas perigoso.

Pode ajudar o jogador a sobreviver financeiramente, mas também pode aumentar alavancagem e risco de falência.

---

# Pagamento antecipado

Status: **pendente**.

Pagamento antecipado deve permitir ao participante:

- quitar contrato antes do prazo;
- reduzir saldo devedor;
- reduzir juros futuros;
- liberar garantia;
- melhorar reputação financeira;
- restaurar capacidade de crédito.

## Regra futura

Pagamento antecipado pode ter:

- desconto;
- taxa administrativa;
- redução proporcional de juros;
- evento de quitação antecipada;
- impacto positivo em reputação financeira.

---

# Integrações ativas

## BankProcessor

Responsável por:

- processar parcela;
- calcular saldo devedor;
- aplicar multa;
- registrar atraso;
- marcar inadimplência;
- marcar quitação;
- consolidar cobrança mensal.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## GameState

Orquestra a cobrança dentro do ciclo mensal.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]

## Participant

Aplica efeitos no participante:

- débito de caixa;
- registro de dívida;
- reputação;
- restrições;
- transações;
- contratos.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]

## EventBus

Distribui eventos de cobrança.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

## NotificationManager

Deve avisar o jogador sobre:

- parcela paga;
- parcela atrasada;
- multa aplicada;
- contrato quitado;
- inadimplência;
- crédito bloqueado;
- risco de execução futura.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]

---

# Integrações futuras

## Garantias

A cobrança deve futuramente acionar execução de garantia em inadimplência prolongada.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Leilões

Garantias executadas devem poder ir a leilão forçado.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]

## Governança e penalidades

Inadimplência grave pode virar problema institucional ou legal.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]

## Reputação

Atrasos e inadimplência devem afetar reputação empresarial e institucional.

Relacionado:

- [[docs/modulos/reputacao|Módulo 19 — Reputação]]

## NPCs

NPCs devem sofrer cobrança pelas mesmas regras-base do jogador.

A personalidade pode afetar:

- chance de tomar dívida;
- chance de atrasar;
- prioridade de pagar dívida;
- tendência a renegociar;
- tolerância a risco;
- venda preventiva de ativos.

Mas NPCs não devem ignorar regras de cobrança.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Gazeta

Eventos graves de cobrança podem virar notícias.

Exemplos:

- NPC importante entra em inadimplência;
- grande contrato é quitado;
- empresário perde imóvel por execução;
- leilão forçado de ativo relevante;
- crise financeira de competidor;
- recuperação financeira após renegociação.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

## Interface

A UI deve futuramente exibir:

- contratos ativos;
- parcelas;
- saldo devedor;
- meses pagos;
- meses em atraso;
- próxima parcela;
- histórico de pagamentos;
- contratos inadimplentes;
- opções de quitação;
- opções de renegociação;
- garantias vinculadas.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/financial_statement_panel.gd|financial_statement_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_panel.gd|bills_panel.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|Godot — credit_rules.csv]]
- [[data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra parâmetros usados pela cobrança, como:

- multa por atraso;
- limite de atraso;
- score mínimo;
- juros;
- limite de contratos ativos;
- penalidades;
- bônus de especialista;
- regras de financiamento e empréstimo.

---

# Regras consolidadas

## Cobrança é mensal

Contratos ativos devem ser cobrados no ciclo mensal.

A cobrança pertence ao fechamento econômico periódico do jogo.

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]

## Dívida deve ter consequência

Dívida não deve ser apenas número visual.

Ela deve afetar:

- caixa;
- patrimônio líquido;
- reputação;
- crédito futuro;
- risco;
- notificações;
- eventos;
- decisões de NPCs;
- governança futura.

## Inadimplência deve escalar

A inadimplência deve ter etapas graduais:

1. atraso simples;
2. multa;
3. reputação reduzida;
4. score piorado;
5. crédito bloqueado;
6. cobrança severa;
7. execução futura de garantia;
8. leilão forçado futuro;
9. penalidade institucional, se aplicável.

## Quitação deve melhorar situação financeira

Ao quitar contrato, o participante deve:

- reduzir dívida;
- liberar capacidade de crédito;
- futuramente liberar garantia;
- melhorar sua posição financeira;
- reduzir risco.

## Jogador e NPCs

Jogador e NPCs seguem as mesmas regras-base.

Diferenças futuras podem vir de:

- personalidade;
- perfil de risco;
- profissionais;
- nível;
- reputação;
- liquidez;
- estratégia;
- histórico de pagamento.

---

# Payload recomendado

## `loan_installment_paid`

```gdscript
{
	"event_id": "loan_installment_paid",
	"source_module": "bancos_credito",
	"participant_id": participant_id,
	"contract_id": contract_id,
	"amount_paid": amount_paid,
	"remaining_balance": remaining_balance,
	"paid_months": paid_months,
	"month": month,
	"year": year
}
```

## `loan_installment_missed`

```gdscript
{
	"event_id": "loan_installment_missed",
	"source_module": "bancos_credito",
	"participant_id": participant_id,
	"contract_id": contract_id,
	"installment_amount": installment_amount,
	"cash_available": cash_available,
	"late_months": late_months,
	"month": month,
	"year": year
}
```

## `loan_defaulted`

```gdscript
{
	"event_id": "loan_defaulted",
	"source_module": "bancos_credito",
	"participant_id": participant_id,
	"contract_id": contract_id,
	"late_months": late_months,
	"remaining_balance": remaining_balance,
	"credit_blocked": true,
	"month": month,
	"year": year
}
```

## `monthly_collection_processed`

```gdscript
{
	"event_id": "monthly_collection_processed",
	"source_module": "bancos_credito",
	"participant_id": participant_id,
	"paid_contracts": paid_contracts,
	"missed_contracts": missed_contracts,
	"defaulted_contracts": defaulted_contracts,
	"total_paid": total_paid,
	"total_late_fees": total_late_fees,
	"month": month,
	"year": year
}
```

---

# Pendências

- Criar painel específico de cobrança.
- Exibir contratos ativos na UI.
- Exibir parcelas e saldo devedor.
- Exibir histórico de pagamentos.
- Exibir meses em atraso.
- Exibir risco de inadimplência.
- Criar pagamento antecipado.
- Criar quitação manual.
- Criar renegociação de dívida.
- Criar refinanciamento.
- Criar cobrança severa.
- Criar execução de garantias.
- Criar leilão forçado por inadimplência.
- Criar notificação específica de vencimento.
- Criar notificação de atraso.
- Criar notificação de crédito bloqueado.
- Criar notícias da Gazeta para grandes inadimplências.
- Criar impacto mais profundo em reputação.
- Criar integração com governança e penalidades.
- Criar comportamento de NPCs para renegociação e venda preventiva de ativos.
- Criar testes específicos para inadimplência prolongada.
- Criar testes de execução de garantia quando implementada.

---

# Critério de conclusão

Status atual: **parcial funcional conforme MVP**.

Critérios já atendidos:

- contratos ativos são cobrados;
- parcelas podem ser pagas;
- saldo devedor reduz;
- meses pagos aumentam;
- contrato pode ser quitado;
- parcela pode atrasar;
- multa por atraso é aplicada;
- reputação pode ser penalizada;
- inadimplência pode ser registrada;
- crédito pode ser bloqueado;
- eventos são emitidos;
- jogador e NPCs podem ser processados;
- integração com ciclo mensal existe;
- documentação atualizada.

Critérios futuros para versão completa:

- painel de cobrança;
- histórico visual de pagamentos;
- pagamento antecipado;
- quitação manual;
- renegociação;
- refinanciamento;
- execução de garantia;
- leilão forçado;
- integração profunda com reputação;
- integração com governança;
- integração com penalidades;
- Gazeta para inadimplência relevante;
- IA de NPCs para gestão de dívida;
- testes automatizados completos.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura atual esperada:

- pagamento de parcela;
- redução de saldo devedor;
- incremento de meses pagos;
- quitação de contrato;
- atraso por falta de caixa;
- multa por atraso;
- inadimplência;
- bloqueio de crédito;
- cobrança mensal;
- totalização de dívida;
- contratos ativos.

Cobertura futura:

- renegociação;
- refinanciamento;
- pagamento antecipado;
- execução de garantia;
- leilão forçado;
- liberação de garantia após quitação;
- impacto profundo em reputação;
- notificações de cobrança;
- Gazeta de inadimplência.

---

# Status

| Área | Status |
|---|---|
| Cobrança mensal | Implementado |
| Pagamento de parcela | Implementado |
| Redução de saldo devedor | Implementado |
| Incremento de meses pagos | Implementado |
| Quitação de contrato | Implementado |
| Parcela não paga | Implementado |
| Multa por atraso | Implementado |
| Penalidade de reputação | Parcial funcional |
| Inadimplência | Implementado |
| Bloqueio de crédito | Implementado |
| Processamento para jogador | Implementado |
| Processamento para NPCs | Parcial funcional |
| Eventos de cobrança | Parcial funcional |
| Notificações de cobrança | Parcial funcional |
| Integração com ciclo mensal | Implementado |
| Integração com save/load | Parcial funcional |
| Visibilidade de contratos no BankPanel genérico | Implementado |
| Pagamento antecipado | Pendente |
| Quitação manual | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Painel de cobrança | Pendente |
| Histórico visual de pagamentos | Pendente |
| Gazeta de inadimplência | Pendente/parcial |

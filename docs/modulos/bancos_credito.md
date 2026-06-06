---
tipo: modulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 11
modulo_nome: Bancos, Crédito e Financiamentos
documento_normativo: true
implementacao: parcial_funcional
---

# Módulo 11 — Bancos, Crédito e Financiamentos

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/submodulos/bancos_credito/_index|Submódulos — Módulo 11]]
- [[docs/regras/_index|Índice de Regras]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]
- [[PAINEL_IP|PAINEL_IP]]

## Fonte oficial

- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]

## Referência mestre

- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]

Referência: Documento mestre, seção 14.

---

# Responsabilidade

Controlar o sistema financeiro institucional do jogo, incluindo:

- Banco IP Patrimônio;
- empréstimos;
- financiamentos;
- garantias;
- crédito patrimonial;
- análise de risco;
- juros;
- parcelas;
- cobrança;
- inadimplência;
- penalidades financeiras;
- bloqueio de crédito;
- integração com reputação;
- integração com patrimônio;
- integração com caixa;
- integração com NPCs;
- integração com profissionais;
- integração com notificações;
- integração futura com execução de garantias;
- integração futura com leilões forçados;
- integração futura com Gazeta.

O Módulo 11 conecta o ciclo econômico do jogador e dos NPCs com crédito, dívida, risco e crescimento patrimonial alavancado.

---

# Submódulos oficiais

| # | Submódulo | Documento | Status |
|---:|---|---|---|
| 1 | Banco IP Patrimônio | [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]] | Implementado |
| 2 | Empréstimos | [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]] | Implementado |
| 3 | Financiamentos | [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]] | Implementado |
| 4 | Garantias | [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]] | Parcial funcional |
| 5 | Crédito patrimonial | [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]] | Parcial |
| 6 | Análise de risco | [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]] | Implementado |
| 7 | Cobrança | [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]] | Parcial funcional |

---

# Estado atual

Status geral: **parcial funcional**.

O Módulo 11 já possui um MVP bancário ativo e testado.

O sistema atual permite:

- analisar crédito;
- aprovar ou reprovar solicitações;
- criar contratos de empréstimo;
- criar contratos de financiamento;
- aplicar amortização SAC;
- calcular score;
- calcular juros por risco;
- usar garantias na análise;
- cobrar parcelas mensalmente;
- reduzir saldo devedor;
- registrar atraso;
- aplicar multa por atraso;
- marcar inadimplência;
- bloquear crédito;
- quitar contrato;
- montar payloads oficiais de eventos de cobrança sem emitir `EventBus` diretamente;
- processar jogador;
- processar NPCs;
- integrar profissional `especialista_credito`;
- emitir eventos;
- gerar notificações básicas;
- persistir contratos no estado do participante.

---

# Implementação atual

## Já implementado

- Banco IP Patrimônio como sistema ativo via [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]].
- Contratos de empréstimo.
- Contratos de financiamento.
- Amortização SAC.
- Análise de crédito por score.
- Garantias básicas.
- Juros por faixa de risco.
- Cobrança mensal.
- Multa por atraso.
- Penalidade de reputação.
- Inadimplência.
- Bloqueio de crédito.
- Quitação de contrato.
- Integração com participantes.
- Integração com NPCs no ciclo mensal.
- Integração com `EventBus` via `GameState`, mantendo processadores de banco sem emissão direta.
- Integração com `NotificationManager`.
- Integração com profissional `especialista_credito`.
- Exposição na UI por `BankPanel.tscn`, usando `BackendModulePanel` para mostrar score, risco, dívida total, contratos ativos, renda mensal, patrimônio e solicitar empréstimos/financiamentos pela guia Banco da Central de Gestão.
- Empréstimos aprovados entram no caixa do jogador, criam dívida, registram extrato e emitem evento.
- Financiamentos aprovados criam dívida, descontam entrada, registram extrato e usam o bem financiado como garantia inicial.
- Regras de balanceamento em CSV.
- Testes GUT específicos para banco/crédito.

## Refatoração de fronteira com GameState

`GameState` continua sendo a fachada do Módulo 11 para a UI e para o ciclo mensal, mas não concentra mais o fluxo operacional de crédito.

`BankProcessor` concentra a regra bancária e agora também fornece `build_collection_events(participant_id, result)`, que converte o resultado de cobrança mensal em payloads oficiais para:

- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_late_fee_applied`;
- `loan_defaulted`;
- `monthly_collection_processed`.

`BankFlowProcessor` aplica a regra bancária nos participantes, registra transações de empréstimos/financiamentos, processa cobrança mensal de jogador e NPCs e devolve eventos prontos.

Com isso, o `GameState` não precisa conhecer a estrutura interna de parcelas, multas, inadimplência, contratos ou transações bancárias. Ele atualiza `player`/`npcs` com o retorno do fluxo e publica os eventos no `EventBus`.

## Ainda não completo

- Execução real de garantias.
- Travamento de ativo dado como garantia.
- Impedimento de venda de ativo garantido.
- Liberação de garantia após quitação.
- Leilão forçado por inadimplência.
- Renegociação de dívida.
- Refinanciamento.
- Pagamento antecipado.
- Quitação manual.
- UI bancária dedicada além da guia Banco atual.
- Painel completo de contratos com ações.
- Painel detalhado de score.
- Simulador de crédito.
- Histórico visual de parcelas.
- Gazeta para grandes créditos, inadimplência e execução.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/financial_statement_panel.gd|financial_statement_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_panel.gd|bills_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|Godot — credit_rules.csv]]
- [[data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra regras e parâmetros de balanceamento bancário, incluindo:

- score mínimo;
- pesos de risco;
- juros por faixa;
- limite sem garantia;
- limite por garantia;
- entrada mínima;
- prazo máximo;
- limite de contratos ativos;
- multa por atraso;
- bônus de especialista.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura esperada:

- análise de crédito;
- cálculo de score;
- aprovação de empréstimo;
- reprovação de empréstimo;
- aprovação de financiamento;
- reprovação por entrada insuficiente;
- cálculo de juros;
- cálculo de parcela SAC;
- pagamento de parcela;
- redução de saldo devedor;
- quitação;
- atraso;
- multa;
- inadimplência;
- bloqueio de crédito;
- garantias;
- especialista de crédito;
- integração com participante.

---

# Regras relacionadas

- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_populacao_demanda|Regras de População e Demanda]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Módulos relacionados

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]
- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais, Habilidades e Educação]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Regras consolidadas

## Banco IP Patrimônio

O Banco IP Patrimônio é a instituição central de crédito do MVP.

Ele deve:

- analisar risco;
- aprovar ou reprovar crédito;
- criar contratos;
- cobrar parcelas;
- registrar inadimplência;
- aplicar penalidades;
- afetar reputação;
- interagir com garantias;
- preservar contratos no save/load.

Relacionado:

- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

## Empréstimos

Empréstimos são crédito de curto e médio prazo.

Regras atuais:

- prazo máximo de 36 meses;
- amortização SAC;
- juros conforme risco;
- limite por score, patrimônio, renda e garantias;
- limite de 3 empréstimos ativos;
- multa por atraso;
- inadimplência;
- bloqueio de crédito.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

Financiamentos são crédito patrimonial de prazo maior, ligado a compra, construção ou expansão de ativos.

Regras atuais:

- entrada mínima de 20%;
- prazo máximo de 120 meses;
- taxa anual base de 8%;
- taxa mensal aproximada de 0,64%;
- amortização SAC;
- limite de 2 financiamentos ativos;
- próprio ativo financiado pode servir como garantia;
- cobrança mensal;
- inadimplência;
- quitação.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Garantias

Garantias aumentam limite e reduzem risco, mas não substituem análise.

Regras atuais:

- empréstimos consideram até 60% do valor da garantia;
- financiamentos consideram até 80% do ativo financiado;
- crédito sem garantia limitado a 30% do patrimônio líquido;
- garantia ainda não é travada nem executada no MVP.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Crédito patrimonial

Crédito patrimonial representa capacidade geral de crédito baseada em:

- patrimônio;
- renda;
- reputação;
- garantias;
- dívidas;
- inadimplência;
- profissionais.

No estado atual, ele existe como base conceitual e parcial dentro do `BankProcessor`, mas ainda não como produto dedicado.

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]

## Análise de risco

A análise de risco usa score de 0 a 100.

Composição atual:

| Fator | Peso |
|---|---:|
| Reputação | 30% |
| Renda mensal | 40% |
| Patrimônio líquido | 30% |

Regras atuais:

- score mínimo para aprovação;
- juros por faixa de risco;
- penalidade por atraso;
- penalidade por inadimplência;
- bloqueio de crédito;
- bônus de especialista.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

## Cobrança

A cobrança mensal transforma contratos em obrigações reais.

Regras atuais:

- contratos ativos são cobrados mensalmente;
- se houver caixa, parcela é paga;
- saldo devedor reduz;
- meses pagos aumentam;
- se saldo chega a zero, contrato é quitado;
- se não houver caixa, parcela atrasa;
- multa é aplicada;
- reputação pode cair;
- inadimplência pode bloquear crédito.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações principais

## Com Núcleo

O Módulo 11 é processado dentro do ciclo econômico do jogo.

A cobrança mensal é integrada ao avanço de tempo em:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

Relacionado:

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e Carregamento]]

## Com Participantes

Participantes fornecem a base econômica para crédito:

- caixa;
- renda;
- patrimônio;
- dívidas;
- reputação;
- restrições;
- histórico de transações;
- contas pendentes;
- contratos ativos.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Com Terrenos e Ativos

Terrenos, imóveis e negócios podem servir como garantia ou objeto de financiamento.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]

## Com NPCs

NPCs usam as mesmas regras-base do jogador.

A personalidade pode afetar:

- tolerância à dívida;
- agressividade financeira;
- risco;
- preferência por financiamento;
- prioridade de pagamento;
- uso de garantias.

Mas personalidade não permite ignorar regras de crédito.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Com Profissionais

O especialista de crédito afeta:

- score de aprovação;
- taxa de juros;
- capacidade de organização financeira.

Regra atual:

```text
especialista_credito:
+10 no score
-10% na taxa de juros
```

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

## Com Governança, Reputação e Penalidades

Inadimplência, atrasos e restrições financeiras devem afetar:

- reputação empresarial;
- reputação institucional;
- risco de crédito;
- acesso a concessões;
- penalidades futuras;
- bloqueios legais;
- confiança de mercado.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]

## Com Leilões

Inadimplência prolongada deve futuramente acionar:

- execução de garantias;
- leilão forçado;
- venda judicial ou institucional;
- liquidação de ativos.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]

## Com Interface e Notificações

A UI deve exibir:

- score de crédito;
- contratos ativos;
- parcelas;
- saldo devedor;
- garantias;
- atrasos;
- inadimplência;
- alertas de vencimento;
- opções de pagamento;
- simulação de crédito.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]

## Com Gazeta

Eventos bancários relevantes podem virar notícia.

Exemplos:

- grande empréstimo aprovado;
- grande financiamento aprovado;
- NPC entra em inadimplência;
- crédito bloqueado;
- execução de garantia;
- leilão forçado;
- crise de dívida;
- recuperação financeira.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Eventos esperados

Eventos bancários atuais ou esperados:

- `credit_analysis_completed`;
- `loan_granted`;
- `financing_granted`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_late_fee_applied`;
- `loan_paid_off`;
- `loan_defaulted`;
- `monthly_collection_processed`.

Eventos futuros:

- `guarantee_locked`;
- `guarantee_released`;
- `guarantee_foreclosed`;
- `forced_auction_started`;
- `debt_renegotiated`;
- `debt_refinanced`;
- `credit_score_updated`;
- `credit_blocked`;
- `credit_restored`.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Pendências principais

- Refinar contratos de crédito e financiamento por tipo.
- Expandir garantias elegíveis.
- Implementar travamento de garantias.
- Impedir venda de ativos dados como garantia.
- Liberar garantias após quitação.
- Implementar execução de garantias.
- Integrar leilões forçados.
- Criar renegociação de dívidas.
- Criar refinanciamento.
- Criar pagamento antecipado.
- Criar quitação manual.
- Criar UI específica e detalhada de crédito:
	- painel de contratos;
	- simulação de empréstimo;
	- simulação de financiamento;
  - análise de risco;
  - histórico de parcelas;
  - garantias vinculadas;
  - alertas de inadimplência.
- Integrar Gazeta com notícias de inadimplência relevante.
- Refinar comportamento de NPCs conforme personalidade.
- Criar balanceamento avançado por nível, reputação e garantia.
- Melhorar integração com reputação institucional.
- Expandir testes para cenários longos de inadimplência e execução.

---

# Critério para considerar completo

O Módulo 11 será considerado completo quando:

- jogador puder contratar empréstimo e financiamento por UI;
- NPCs puderem usar crédito estrategicamente;
- contratos forem persistidos;
- parcelas forem cobradas mensalmente;
- saldo devedor for reduzido corretamente;
- contratos puderem ser quitados;
- atrasos gerarem multa;
- inadimplência gerar penalidades reais;
- score de crédito for visível e compreensível;
- garantias forem travadas;
- garantias forem liberadas após quitação;
- garantias puderem ser executadas;
- leilão forçado estiver integrado;
- renegociação estiver implementada;
- refinanciamento estiver implementado;
- notificações cobrirem vencimento, atraso, quitação e bloqueio;
- Gazeta puder cobrir eventos financeiros relevantes;
- save/load preservar contratos, garantias e inadimplência;
- testes automatizados cobrirem fluxo completo de crédito.

---

# Status geral

| Área | Status |
|---|---|
| Banco IP Patrimônio | Implementado |
| Empréstimos | Implementado |
| Financiamentos | Implementado |
| Contratos financeiros | Implementado |
| Amortização SAC | Implementado |
| Análise de risco | Implementado |
| Score de crédito | Implementado |
| Juros por faixa de risco | Implementado |
| Garantias influenciando limite | Parcial funcional |
| Crédito patrimonial dedicado | Parcial |
| Cobrança mensal | Implementado |
| Pagamento de parcelas | Implementado |
| Quitação de contrato | Implementado |
| Multa por atraso | Implementado |
| Inadimplência | Implementado |
| Bloqueio de crédito | Implementado |
| Penalidade de reputação | Parcial funcional |
| Integração com NPCs | Parcial funcional |
| Integração com ciclo mensal | Implementado |
| Integração com EventBus | Parcial funcional |
| Integração com NotificationManager | Parcial funcional |
| Integração com save/load | Parcial funcional |
| Painel bancário genérico | Implementado |
| UI bancária dedicada | Pendente |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| Pagamento antecipado | Pendente |
| Gazeta bancária | Pendente/parcial |

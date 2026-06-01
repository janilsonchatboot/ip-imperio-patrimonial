---
tipo: indice_submodulo
status: vigente
projeto: IP — Império Patrimonial
modulo: 11
modulo_nome: Bancos, Crédito e Financiamentos
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulos — Módulo 11 — Bancos, Crédito e Financiamentos

Este índice organiza a documentação do **Módulo 11 — Bancos, Crédito e Financiamentos** conforme [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]], [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]] e [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]].

O Módulo 11 conecta caixa, patrimônio, renda mensal, risco, garantias, dívidas, contratos, juros, cobrança, inadimplência e reputação institucional.

---

# Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/regras/_index|Índice de Regras]]
- [[PAINEL_IP|PAINEL_IP]]

---

# Módulo pai

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]

---

# Regras relacionadas

- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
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

# Responsabilidade do módulo

Controlar:

- Banco IP Patrimônio;
- empréstimos;
- financiamentos;
- contratos financeiros;
- parcelas;
- amortização;
- juros;
- garantias;
- crédito patrimonial;
- análise de risco;
- cobrança;
- inadimplência;
- quitação;
- bloqueio de crédito;
- impacto em reputação;
- integração futura com execução de garantias;
- integração futura com leilões forçados;
- integração futura com penalidades e governança avançada.

---

# Submódulos

| # | Submódulo | Documento | Status |
|---:|---|---|---|
| 1 | Banco IP Patrimônio | [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]] | Implementado |
| 2 | Empréstimos | [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]] | Implementado |
| 3 | Financiamentos | [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]] | Implementado |
| 4 | Garantias | [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]] | Parcial funcional |
| 5 | Crédito patrimonial | [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito patrimonial]] | Parcial |
| 6 | Análise de risco | [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de risco]] | Implementado |
| 7 | Cobrança | [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]] | Parcial funcional |

---

# Implementação atual

Status geral: **parcial funcional**.

O Módulo 11 já possui implementação funcional de MVP bancário por meio do [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]].

## Já existente

- Análise de crédito.
- Score de crédito.
- Faixas de risco.
- Juros por risco.
- Solicitação de empréstimo.
- Solicitação de financiamento.
- Contratos persistentes.
- Amortização SAC.
- Pagamento de parcelas.
- Redução de saldo devedor.
- Controle de meses pagos.
- Quitação de contrato.
- Cobrança mensal.
- Atraso de parcela.
- Multa por atraso.
- Inadimplência.
- Bloqueio de crédito.
- Penalidade de reputação.
- Limite por garantias.
- Especialista de crédito com bônus.
- Integração com jogador e NPCs.
- Painel bancário genérico no `BankPanel.tscn`, exibindo score, risco, dívida total e contratos ativos.
- Testes automatizados relacionados ao `BankProcessor`.

## Ainda não completo

- Execução real de garantias.
- Leilão forçado de garantia.
- Renegociação de dívida.
- Refinanciamento.
- UI bancária dedicada além do painel genérico atual.
- Histórico visual completo de contratos.
- Notificações específicas mais detalhadas.
- Gazeta para inadimplência, grandes financiamentos e execução de garantias.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/financial_statement_panel.gd|financial_statement_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_panel.gd|bills_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra regras de crédito e parâmetros de balanceamento bancário.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Regras consolidadas

## Crédito e dívida

- Empréstimos e financiamentos devem gerar contratos persistentes.
- Contratos devem registrar:
  - `contract_id`;
  - tipo;
  - status;
  - participante tomador;
  - valor principal;
  - saldo devedor;
  - juros;
  - prazo;
  - parcela;
  - meses pagos;
  - meses em atraso;
  - garantias;
  - histórico mínimo de pagamento.
- Dívida reduz capacidade financeira.
- Dívida afeta risco de crédito.
- Inadimplência deve comprometer reputação.
- Jogador e NPCs devem usar regras-base semelhantes.

## Empréstimos

- Crédito de curto e médio prazo.
- Prazo máximo previsto no MVP: até 36 meses.
- Taxas variam conforme risco.
- Limite considera patrimônio, renda, reputação e garantias.
- Contratos usam cobrança mensal.
- Pode haver multa por atraso.
- Pode haver bloqueio de crédito em caso de inadimplência grave.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

- Crédito voltado à aquisição, construção ou expansão patrimonial.
- Prazo maior que empréstimos.
- Exige entrada.
- O próprio ativo financiado pode atuar como garantia.
- Deve gerar contrato persistente.
- Usa amortização SAC.
- Deve integrar futuramente compra de imóveis, obras e expansão.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Garantias

Garantias podem incluir:

- imóveis;
- terrenos;
- negócios;
- ativos estratégicos;
- recebíveis;
- participação societária futura;
- patrimônio líquido;
- ativo financiado.

A garantia deve influenciar:

- limite de crédito;
- taxa de juros;
- risco de aprovação;
- consequência da inadimplência.

No estado atual, garantias já influenciam limite e análise, mas execução de garantia ainda é pendente.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Análise de risco

A análise de risco deve considerar:

- caixa atual;
- renda mensal;
- patrimônio líquido;
- dívidas existentes;
- reputação institucional;
- histórico de inadimplência;
- nível do participante;
- estabilidade dos ativos;
- garantias disponíveis;
- governança;
- profissionais contratados.

No MVP atual, a análise já considera score, reputação, renda, patrimônio, garantias, bloqueio de crédito e bônus de especialista.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de risco]]

## Cobrança

A cobrança deve integrar:

- vencimento de parcelas;
- pagamento mensal;
- atraso;
- multa;
- juros de atraso;
- notificações;
- reputação;
- inadimplência;
- bloqueio de crédito;
- quitação;
- execução futura de garantia;
- leilão forçado futuro;
- penalidades futuras.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações importantes

## Com o Núcleo

O [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]] aciona ciclos mensais e eventos globais.

Integrações principais:

- virada mensal;
- cobrança mensal;
- eventos bancários;
- save/load;
- autosave;
- comunicação via `EventBus`.

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

## Com Participantes

O [[docs/modulos/participantes|Módulo 2 — Participantes]] fornece a entidade econômica base:

- caixa;
- patrimônio;
- renda;
- dívidas;
- ativos;
- reputação;
- nível;
- restrições;
- contas pendentes.

## Com Terrenos e Ativos

O [[docs/modulos/terrenos|Módulo 4 — Terrenos]] e o [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]] fornecem ativos que podem virar garantia.

Exemplos:

- lote urbano;
- imóvel pronto;
- negócio em operação;
- construção em desenvolvimento;
- ativo estratégico.

## Com Utilidades

O [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]] pode gerar custos recorrentes e influenciar risco financeiro do participante.

## Com Leilões

O [[docs/modulos/leiloes|Módulo 13 — Leilões]] será necessário para:

- execução de garantias;
- leilões forçados;
- liquidação de ativos inadimplentes;
- disputa por ativos retomados;
- venda judicial ou institucional de bens.

## Com NPCs

O [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]] deve usar o sistema bancário com regras-base semelhantes às do jogador.

NPCs podem:

- tomar empréstimos;
- financiar ativos;
- pagar parcelas;
- atrasar pagamentos;
- sofrer inadimplência;
- perder reputação;
- disputar ativos retomados futuramente.

## Com Governança e Reputação

O [[docs/modulos/governanca|Módulo 15 — Governança]] e o [[docs/modulos/reputacao|Módulo 19 — Reputação]] devem afetar:

- aprovação de crédito;
- juros;
- limite disponível;
- sanções por inadimplência;
- acesso a concessões;
- confiança institucional;
- risco legal.

## Com Penalidades

O [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]] deve futuramente tratar casos graves:

- fraude;
- calote estrutural;
- execução judicial;
- bloqueio patrimonial;
- restrições institucionais.

## Com Profissionais

O [[docs/modulos/profissionais|Módulo 17 — Profissionais]] pode afetar:

- redução de juros;
- melhoria de análise de risco;
- renegociação;
- prevenção de inadimplência;
- organização financeira;
- governança bancária.

## Com Gazeta

O [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]] pode transformar eventos bancários relevantes em notícias.

Exemplos:

- grande financiamento aprovado;
- inadimplência de grande empresário;
- execução de garantia;
- leilão forçado;
- crescimento alavancado;
- crise de dívida de NPC.

## Com Interface e Notificações

O [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]] e o [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]] devem exibir:

- contratos ativos;
- parcelas;
- saldo devedor;
- score de crédito;
- aprovação/reprovação;
- contas e dívidas;
- alertas de vencimento;
- atraso;
- inadimplência;
- quitação.

---

# Eventos esperados

Eventos bancários já existentes ou esperados:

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
- `credit_blocked`;
- `credit_restored`.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

---

# Pendências macro

- Evoluir o painel bancário genérico para UI bancária dedicada.
- Criar painel de contratos ativos.
- Criar painel de solicitação de crédito.
- Criar painel de score de crédito.
- Criar histórico visual de parcelas.
- Criar pagamento manual ou antecipado de contratos.
- Criar renegociação de dívidas.
- Criar refinanciamento.
- Criar travamento de garantias.
- Criar liberação de garantia após quitação.
- Criar execução de garantias.
- Criar leilão forçado integrado ao Módulo 13.
- Criar notificação específica para vencimento e atraso.
- Criar notícias da Gazeta para eventos bancários relevantes.
- Criar regras mais profundas de alavancagem patrimonial.
- Criar integração completa com governança, penalidades e reputação.

---

# Critério de conclusão

O índice do Módulo 11 estará completo quando todos os submódulos bancários tiverem:

- objetivo definido;
- regra consolidada;
- implementação atual documentada;
- integrações mapeadas;
- pendências claras;
- status atualizado;
- testes relacionados;
- links para scripts reais;
- dados relacionados;
- eventos esperados.

O Módulo 11 será considerado completo quando suportar:

- empréstimos;
- financiamentos;
- score de crédito;
- risco;
- garantias;
- cobrança;
- inadimplência;
- quitação;
- bloqueio de crédito;
- execução de garantias;
- leilão forçado;
- renegociação;
- refinanciamento;
- integração com NPCs;
- integração com reputação;
- integração com governança;
- interface bancária;
- notificações;
- Gazeta;
- save/load consistente;
- testes automatizados de ciclo bancário.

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
| Integração com save/load | Parcial funcional |
| Painel bancário genérico | Implementado |
| UI bancária dedicada | Pendente |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| Gazeta bancária | Pendente/parcial |

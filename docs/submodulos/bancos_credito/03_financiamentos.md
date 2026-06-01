---
tipo: submodulo
status: implementado
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.3
submodulo_nome: Financiamentos
documento_normativo: true
implementacao: ativa
---

# Submódulo 11.3 — Financiamentos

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
- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]
- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir as regras de **financiamentos patrimoniais** do jogo.

Financiamentos são contratos de crédito de prazo mais longo, usados para aquisição, construção ou expansão de ativos patrimoniais.

No MVP atual, o financiamento serve principalmente como base para operações imobiliárias e patrimoniais estruturadas.

---

# Estado atual

Status: **implementado**.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

O sistema atual já permite:

- análise de crédito;
- solicitação de financiamento;
- validação de entrada mínima;
- aprovação/reprovação;
- criação de contrato;
- débito da entrada;
- registro do saldo financiado como dívida;
- uso do próprio ativo como garantia;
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

- Financiamento imobiliário.
- Financiamento de compra, construção ou expansão patrimonial.
- Entrada mínima de **20%**.
- Prazo máximo atual: **120 meses**.
- Taxa anual base: **8% ao ano**.
- Taxa mensal aproximada: **0,64% ao mês**.
- Amortização pelo sistema **SAC**.
- Garantia pelo próprio ativo financiado.
- Garantia considerada até **80%** do valor do ativo.
- Limite de **2 financiamentos ativos simultâneos**.
- Cobrança automática de parcelas no ciclo mensal.
- Multa por atraso.
- Penalidade reputacional em caso de atraso/inadimplência.
- Possibilidade futura de execução de garantia e leilão forçado.

---

# Diferença entre empréstimo e financiamento

| Critério | Empréstimo | Financiamento |
|---|---|---|
| Finalidade | Caixa livre, curto/médio prazo | Compra, construção ou expansão de ativo |
| Prazo | Menor | Maior |
| Garantia | Opcional ou por ativos diversos | Normalmente o próprio ativo financiado |
| Entrada | Não necessariamente exige | Exige entrada mínima |
| Taxa | Maior, conforme risco mensal | Menor, base anual convertida |
| Risco | Mais flexível | Vinculado ao ativo |
| Execução futura | Pode executar garantia dada | Pode executar o próprio ativo financiado |
| Uso no MVP | Capital de giro | Aquisição patrimonial |

---

# Regras operacionais

## Contratação

Um financiamento só pode ser concedido se o participante cumprir os critérios mínimos definidos pelo Banco IP Patrimônio.

A aprovação considera:

- caixa disponível para entrada;
- renda mensal;
- patrimônio líquido;
- reputação;
- dívidas existentes;
- garantias;
- ativo financiado;
- número de financiamentos ativos;
- bloqueio de crédito;
- presença de especialista de crédito.

## Entrada mínima

O financiamento exige entrada mínima.

Regra atual:

```text
entrada mínima = 20% do valor total
```

Se o participante não tiver caixa suficiente para a entrada, o financiamento deve ser recusado.

## Valor financiado

O valor financiado corresponde a:

```text
valor_financiado = valor_total - entrada
```

A entrada é debitada do caixa.

O saldo financiado vira contrato de dívida.

## Prazo

Prazo máximo atual:

```text
120 meses
```

Esse prazo representa financiamento de longo prazo, especialmente para aquisição ou expansão de ativos patrimoniais.

## Taxa de juros

Taxa anual base:

```text
8% ao ano
```

A taxa é convertida para taxa mensal aproximada.

A taxa pode ser afetada por:

- risco;
- reputação;
- score de crédito;
- profissional especialista;
- regras futuras de governança;
- regras futuras de mercado.

## Amortização

O financiamento usa amortização SAC.

Isso significa que:

- a amortização do principal é constante;
- os juros incidem sobre o saldo devedor;
- a parcela tende a diminuir com o tempo;
- o saldo devedor reduz a cada pagamento bem-sucedido.

## Garantia

O próprio ativo financiado pode atuar como garantia.

Regra atual:

```text
garantia considerada até 80% do valor do ativo
```

No estado atual, a garantia influencia a análise e o limite.

Ainda falta:

- travamento real do ativo;
- impedimento de venda enquanto houver dívida;
- execução da garantia;
- leilão forçado;
- retomada do ativo.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]

## Limite de financiamentos ativos

Regra atual:

```text
máximo de 2 financiamentos ativos
```

Essa regra evita alavancagem excessiva no MVP.

---

# Cobrança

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
- inadimplência prolongada pode escalar para cobrança severa;
- crédito pode ser bloqueado;
- futuramente o ativo financiado poderá ser executado.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações ativas

## Núcleo

O financiamento se integra ao ciclo mensal do Núcleo.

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

Financiamentos afetam:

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

## Terrenos e construções

Financiamentos devem futuramente se integrar diretamente a:

- compra de terrenos;
- compra de imóveis;
- construção de empreendimentos;
- expansão de ativos;
- obras estratégicas.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]

## NPCs

NPCs podem usar financiamentos pelas mesmas regras-base do jogador.

A personalidade pode alterar:

- disposição para financiar;
- tolerância a dívida;
- preferência por ativos financiados;
- agressividade de alavancagem;
- risco de inadimplência.

Mas NPCs não devem ignorar regras financeiras.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Profissionais

O profissional `especialista_credito` afeta financiamentos com:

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

Eventos de financiamento são publicados no `EventBus` e podem gerar notificações.

Eventos relacionados:

- `financing_granted`;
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

Eventos de financiamento podem futuramente virar notícias quando forem relevantes.

Exemplos:

- grande financiamento aprovado;
- financiamento estratégico de NPC;
- compra de ativo relevante financiado;
- inadimplência de financiamento importante;
- retomada de ativo;
- leilão forçado de imóvel financiado.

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

- entrada mínima;
- prazo máximo;
- taxa anual;
- taxa mensal calculada;
- limite de financiamentos ativos;
- limite por garantia;
- penalidade por atraso;
- score mínimo;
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
- aprovação de financiamento;
- reprovação por entrada insuficiente;
- reprovação por score;
- limite de financiamentos ativos;
- cálculo de taxa mensal;
- cálculo de parcela SAC;
- débito da entrada;
- criação de contrato;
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

# Regras consolidadas

## Financiamento patrimonial

O financiamento deve ser usado para viabilizar aquisição, construção ou expansão de ativo.

Ele não é apenas caixa livre.

O crédito deve estar vinculado a um objeto financiado.

## Contrato

Todo financiamento aprovado deve gerar contrato persistente.

Um contrato deve registrar:

- `contract_id`;
- tipo;
- status;
- participante tomador;
- valor total;
- entrada;
- valor financiado;
- saldo devedor;
- taxa de juros;
- prazo;
- meses pagos;
- meses em atraso;
- parcela;
- ativo financiado;
- garantias;
- histórico de pagamento.

## Ativo financiado

O ativo financiado deve ser tratado como garantia principal.

Enquanto houver saldo devedor, futuramente o ativo deve:

- ficar marcado como financiado;
- não poder ser vendido livremente sem quitação ou autorização;
- poder ser executado em inadimplência grave;
- poder ir a leilão forçado.

## Inadimplência

A inadimplência deve gerar consequências graduais:

1. parcela não paga;
2. multa por atraso;
3. queda de reputação;
4. aumento de risco;
5. bloqueio de crédito;
6. execução futura do ativo financiado;
7. leilão forçado futuro;
8. possível notícia na Gazeta.

---

# Pendências futuras

- Integrar financiamento diretamente na compra de imóveis.
- Integrar financiamento diretamente na construção.
- Integrar financiamento diretamente na expansão de ativos.
- Criar simulação de financiamento na UI.
- Criar painel de contratos financiados.
- Criar visualização de parcelas.
- Criar visualização de saldo devedor.
- Criar quitação antecipada.
- Criar renegociação.
- Criar refinanciamento.
- Marcar ativo como financiado.
- Travar ativo financiado enquanto houver saldo devedor.
- Impedir venda livre de ativo financiado.
- Executar ativo financiado em inadimplência grave.
- Integrar execução com leilão forçado.
- Criar Gazeta para grandes financiamentos e retomadas.
- Refinar comportamento de NPCs conforme personalidade.
- Balancear taxa, entrada, prazo e limite por nível.
- Integrar com governança, reputação e penalidades.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/interface|Módulo 22 — Interface]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]

---

# Critério de conclusão

Status atual: **implementado conforme critérios mínimos do MVP**.

Critérios atendidos:

- regra executável;
- análise de crédito;
- validação de entrada;
- aprovação/reprovação;
- criação de contrato;
- débito da entrada;
- registro do valor financiado;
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

- integração direta com compra/construção;
- execução do ativo financiado;
- leilão forçado;
- painel dedicado de financiamento além do painel bancário genérico atual;
- simulação de financiamento;
- quitação antecipada;
- renegociação;
- refinanciamento;
- histórico financeiro detalhado;
- Gazeta com eventos relevantes;
- IA de financiamento mais sofisticada para NPCs.

---

# Status

| Área | Status |
|---|---|
| Financiamentos | Implementado |
| Análise de crédito | Implementado |
| Score de crédito | Implementado |
| Validação de entrada mínima | Implementado |
| Entrada mínima de 20% | Implementado |
| Prazo até 120 meses | Implementado |
| Taxa anual base | Implementado |
| Conversão para taxa mensal | Implementado |
| Contrato persistente | Implementado |
| Amortização SAC | Implementado |
| Débito da entrada | Implementado |
| Registro do saldo financiado | Implementado |
| Cobrança mensal | Implementado |
| Pagamento de parcela | Implementado |
| Redução de saldo devedor | Implementado |
| Multa por atraso | Implementado |
| Inadimplência | Implementado |
| Bloqueio de crédito | Implementado |
| Quitação | Implementado |
| Especialista de crédito | Implementado |
| Garantia pelo ativo financiado | Parcial funcional |
| Integração com NPCs | Parcial funcional |
| Integração com EventBus | Parcial funcional |
| Integração com notificações | Parcial funcional |
| Visibilidade no BankPanel genérico | Implementado |
| Integração direta com compra/construção | Pendente |
| Execução de ativo financiado | Pendente |
| Leilão forçado | Pendente |
| Renegociação | Pendente |
| Refinanciamento | Pendente |
| UI dedicada de financiamento | Pendente |
| Gazeta de financiamento | Pendente/parcial |

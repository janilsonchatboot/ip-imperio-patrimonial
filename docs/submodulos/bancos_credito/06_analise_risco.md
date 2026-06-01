---
tipo: submodulo
status: implementado
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.6
submodulo_nome: Análise de Risco
documento_normativo: true
implementacao: ativa
---

# Submódulo 11.6 — Análise de Risco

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
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir os critérios de **aprovação de crédito, classificação de risco e definição de taxa de juros** para empréstimos e financiamentos.

A análise de risco mede a capacidade do participante de assumir dívida com base em:

- reputação empresarial;
- renda mensal;
- patrimônio líquido;
- histórico de inadimplência;
- atrasos;
- restrições de crédito;
- garantias;
- profissionais contratados;
- contratos ativos;
- capacidade de pagamento;
- exposição financeira.

---

# Estado atual

Status: **implementado**.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

A análise de risco já influencia:

- aprovação ou reprovação de crédito;
- taxa de juros;
- valor aprovado;
- efeito do especialista de crédito;
- bloqueio por restrição;
- penalidades por atraso;
- penalidades por inadimplência;
- limites de empréstimo;
- limites de financiamento;
- capacidade de assumir novos contratos.

---

# Modelo de score de crédito

O score de crédito varia de **0 a 100**.

## Componentes do score

| Componente | Peso | Fonte | Normalização |
|---|---:|---|---|
| Reputação empresarial | 30% | `reputation.business` de -100 a 100 | `(business + 100) / 2` |
| Renda mensal | 40% | `monthly_income` | teto de R$ 500.000,00 = 100 |
| Patrimônio líquido | 30% | `net_worth` | teto de R$ 10.000.000,00 = 100 |

## Fórmula conceitual

```text
score_credito =
    reputacao_normalizada * 0.30
  + renda_normalizada * 0.40
  + patrimonio_normalizado * 0.30
```

## Exemplo

Participante com:

```text
reputação empresarial = 60
renda mensal = R$ 250.000
patrimônio líquido = R$ 5.000.000
```

Normalização:

```text
reputacao_normalizada = (60 + 100) / 2 = 80
renda_normalizada = 250.000 / 500.000 * 100 = 50
patrimonio_normalizado = 5.000.000 / 10.000.000 * 100 = 50
```

Resultado:

```text
score_credito =
    80 * 0.30
  + 50 * 0.40
  + 50 * 0.30

score_credito = 24 + 20 + 15 = 59
```

Score final:

```text
59
```

---

# Faixas de risco

As faixas de risco definem juros, aprovação e severidade da análise.

| Score | Risco | Situação | Taxa mensal sugerida |
|---:|---|---|---:|
| 80 a 100 | Baixíssimo | Cliente forte, alta confiança | 2,0% |
| 65 a 79 | Baixo | Cliente saudável | 3,5% |
| 50 a 64 | Moderado | Crédito possível com atenção | 5,75% |
| 30 a 49 | Elevado | Crédito caro e limitado | 8,0% |
| 0 a 29 | Crítico | Crédito recusado ou bloqueado | 12,0% / recusado |

## Score mínimo

Regra atual:

```text
score mínimo para aprovação = 30
```

Participantes abaixo desse limite devem ter crédito recusado.

---

# Regras operacionais

## Aprovação

A aprovação deve considerar:

- score final;
- valor solicitado;
- limite permitido;
- garantias disponíveis;
- renda mensal;
- patrimônio líquido;
- reputação;
- contratos ativos;
- restrições de crédito;
- histórico de atraso;
- presença de especialista de crédito.

A análise não deve olhar apenas para patrimônio.

Um participante pode ter patrimônio alto, mas ser recusado se tiver:

- renda baixa;
- crédito bloqueado;
- inadimplência;
- muitos contratos ativos;
- reputação muito ruim;
- garantias insuficientes;
- risco excessivo.

## Reprovação

Um crédito pode ser reprovado por:

- score abaixo do mínimo;
- crédito bloqueado;
- valor solicitado acima do limite;
- número máximo de contratos ativos;
- entrada insuficiente em financiamento;
- garantias insuficientes;
- histórico de inadimplência;
- caixa incompatível com a operação;
- reputação muito baixa;
- risco financeiro extremo.

## Taxa de juros

A taxa de juros depende da faixa de risco.

Quanto maior o risco, maior a taxa.

A taxa pode ser ajustada por:

- especialista de crédito;
- garantias;
- reputação;
- regras futuras de governança;
- nível do participante;
- risco institucional;
- histórico de pagamento.

## Garantias

Garantias reduzem risco e aumentam limite, mas não eliminam a análise de risco.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Especialista de crédito

O profissional `especialista_credito` já afeta a análise.

Regra atual:

```text
score_credito += 10
taxa_juros *= 0.90
```

Ou seja:

- bônus de `+10` no score;
- redução de `10%` na taxa de juros.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

---

# Penalidades por inadimplência

## Crédito bloqueado

Se o participante possuir restrição `credit_blocked`, novos créditos devem ser recusados.

Essa restrição representa risco financeiro grave.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

## Histórico de inadimplência

Histórico grave de inadimplência deve reduzir drasticamente o score.

Regra atual/conceitual:

```text
inadimplência grave reduz score em 50%
```

## Meses em atraso

Cada mês em atraso pode reduzir o score ou aumentar a severidade do risco.

Regra atual/conceitual:

```text
cada mês em atraso reduz score em 15%
```

## Consequências esperadas

A inadimplência pode gerar:

- crédito bloqueado;
- juros maiores;
- reprovação;
- queda de reputação;
- execução futura de garantia;
- leilão forçado futuro;
- notícia negativa na Gazeta;
- restrições de governança.

---

# Limites de crédito

## Sem garantia

O limite sem garantia é baseado no patrimônio líquido.

Regra atual:

```text
limite_sem_garantia = patrimonio_liquido * 0.30
```

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]

## Com garantia para empréstimo

Regra atual:

```text
limite_por_garantia_emprestimo = valor_garantias * 0.60
```

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Com garantia para financiamento

Regra atual:

```text
limite_por_garantia_financiamento = valor_ativo_financiado * 0.80
```

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

---

# Contratos ativos

A análise de risco também deve considerar a quantidade de contratos ativos.

Regras atuais:

| Tipo | Limite atual |
|---|---:|
| Empréstimos ativos | 3 |
| Financiamentos ativos | 2 |

Esses limites reduzem alavancagem excessiva no MVP.

---

# Integrações ativas

## BankProcessor

O `BankProcessor` calcula score, risco, taxa e limites.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Participantes

A análise usa dados econômicos do participante:

- caixa;
- renda mensal;
- patrimônio líquido;
- reputação;
- dívidas;
- restrições;
- ativos;
- contratos;
- contas pendentes.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Empréstimos

Empréstimos usam a análise de risco para aprovação, juros e limite.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

Financiamentos usam a análise para aprovação, validação de risco, entrada e limite.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Garantias

Garantias afetam limite e risco percebido.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Crédito patrimonial

O crédito patrimonial é a base conceitual da capacidade de crédito.

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]

## Cobrança

A cobrança altera risco futuro por meio de atrasos, multas e inadimplência.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações futuras

## NPCs

NPCs devem usar análise de risco pelas mesmas regras-base do jogador.

A personalidade pode afetar:

- tolerância a risco;
- frequência de solicitação de crédito;
- preferência por dívida;
- uso de garantias;
- sensibilidade a juros;
- tendência a alavancagem.

Mas a personalidade não deve permitir ignorar score, bloqueio ou limite.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Governança

Governança deve afetar risco por meio de:

- pendências legais;
- multas;
- impostos atrasados;
- reputação institucional;
- auditorias;
- penalidades;
- bloqueios;
- estado legal.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]

## Reputação

Reputação institucional, social e empresarial deve afetar risco de forma mais profunda futuramente.

Relacionado:

- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]

## Profissionais

Profissionais podem ampliar o modelo de risco.

Exemplos:

- especialista de crédito;
- contador;
- advogado;
- gestor patrimonial;
- consultor financeiro;
- gestor de risco.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]

## Gazeta

Eventos de risco podem gerar notícias.

Exemplos:

- crédito negado a empresário famoso;
- grande financiamento aprovado;
- empresa em risco de inadimplência;
- NPC com crédito bloqueado;
- crise de dívida;
- recuperação financeira.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|Godot — credit_rules.csv]]
- [[data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra parâmetros usados pela análise de risco, como:

- score mínimo;
- juros por faixa de risco;
- limites por garantia;
- limite sem garantia;
- prazo máximo;
- entrada mínima;
- penalidade por atraso;
- bônus de especialista;
- limite de contratos ativos.

---

# Eventos esperados

Eventos atuais ou relacionados:

- `credit_analysis_completed`;
- `loan_granted`;
- `financing_granted`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_defaulted`;
- `monthly_collection_processed`.

Eventos futuros específicos de risco:

| Evento | Uso |
|---|---|
| `credit_score_updated` | Score recalculado |
| `risk_band_changed` | Faixa de risco alterada |
| `credit_denied_by_risk` | Crédito negado por risco |
| `credit_denied_by_restriction` | Crédito negado por restrição |
| `credit_rate_adjusted` | Taxa ajustada por risco/profissional |
| `credit_blocked` | Crédito bloqueado |
| `credit_restored` | Crédito restaurado |

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Regras consolidadas

## Score não é aprovação automática

Score alto melhora chance de aprovação, mas não garante crédito se houver:

- valor solicitado acima do limite;
- contratos ativos em excesso;
- entrada insuficiente;
- crédito bloqueado;
- garantia inválida;
- regra específica do produto não atendida.

## Garantia não substitui reputação

Garantia aumenta limite, mas participante com reputação muito ruim ou restrição grave pode ser recusado.

## Renda é mais importante para parcela

Patrimônio sustenta garantia e limite.

Renda mensal sustenta pagamento recorrente.

Por isso, renda possui maior peso no score atual.

## Inadimplência deve pesar forte

Atrasos e inadimplência devem afetar:

- score;
- juros;
- limite;
- reputação;
- aprovação futura;
- acesso a concessões;
- risco de execução de garantia.

## Jogador e NPCs

Jogador e NPCs seguem as mesmas regras-base de análise.

Diferenças futuras podem vir de:

- personalidade;
- tolerância a risco;
- estratégia;
- reputação;
- profissionais;
- histórico financeiro;
- nível;
- garantias.

---

# Pendências

- Criar função pública para consultar score atual sem solicitar crédito.
- Criar histórico de score.
- Criar histórico de mudanças de risco.
- Criar painel de análise de risco.
- Mostrar fatores que aumentam/reduzem score.
- Mostrar motivo de reprovação de crédito.
- Integrar contas atrasadas e impostos vencidos ao risco.
- Integrar governança e penalidades ao score.
- Integrar reputação institucional e social de forma mais detalhada.
- Integrar liquidez dos ativos.
- Integrar comprometimento de renda.
- Integrar endividamento patrimonial.
- Criar variação de juros por garantia e liquidez.
- Criar comportamento de NPCs baseado em faixa de risco.
- Criar notícias da Gazeta para risco financeiro relevante.
- Criar notificações de piora/melhora de score.

---

# Critério de conclusão

Status atual: **implementado conforme critérios mínimos do MVP**.

Critérios atendidos:

- score de crédito;
- pesos de reputação, renda e patrimônio;
- normalização dos fatores;
- faixa de risco;
- taxa por risco;
- score mínimo;
- bloqueio de crédito;
- impacto de inadimplência;
- impacto de atraso;
- bônus de especialista;
- integração com empréstimos;
- integração com financiamentos;
- integração com garantias;
- integração com cobrança;
- testes automatizados relacionados ao `BankProcessor`.

Critérios futuros para versão completa:

- histórico de score;
- painel visual de risco;
- motivos detalhados de reprovação;
- integração com governança avançada;
- integração com liquidez de ativos;
- cálculo de comprometimento de renda;
- cálculo de endividamento patrimonial;
- notificações de score;
- Gazeta para eventos de risco;
- IA de NPCs baseada em risco.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura esperada:

- cálculo de score;
- normalização de reputação;
- normalização de renda;
- normalização de patrimônio;
- classificação de risco;
- taxa por risco;
- reprovação por score baixo;
- reprovação por crédito bloqueado;
- aprovação com score suficiente;
- bônus de especialista;
- redução de juros por especialista;
- impacto de garantias;
- integração com empréstimos;
- integração com financiamentos;
- integração com cobrança.

---

# Status

| Área | Status |
|---|---|
| Análise de risco | Implementado |
| Score 0–100 | Implementado |
| Peso de reputação | Implementado |
| Peso de renda | Implementado |
| Peso de patrimônio | Implementado |
| Normalização de reputação | Implementado |
| Normalização de renda | Implementado |
| Normalização de patrimônio | Implementado |
| Score mínimo | Implementado |
| Faixas de risco | Implementado |
| Juros por faixa | Implementado |
| Crédito bloqueado | Implementado |
| Penalidade por inadimplência | Implementado |
| Penalidade por atraso | Implementado |
| Especialista de crédito | Implementado |
| Integração com empréstimos | Implementado |
| Integração com financiamentos | Implementado |
| Integração com garantias | Parcial funcional |
| Integração com cobrança | Implementado |
| Histórico de score | Pendente |
| Motivos detalhados de reprovação | Pendente |
| UI de análise de risco | Pendente |
| Liquidez de ativos no score | Pendente |
| Comprometimento de renda | Pendente |
| Endividamento patrimonial | Pendente |
| Gazeta de risco financeiro | Pendente/parcial |
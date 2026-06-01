---
tipo: submodulo
status: parcial
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.5
submodulo_nome: Crédito Patrimonial
documento_normativo: true
implementacao: parcial
---

# Submódulo 11.5 — Crédito Patrimonial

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
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir o sistema de **crédito baseado em patrimônio, renda e garantias**.

Crédito patrimonial representa a capacidade financeira do participante de tomar recursos com base em:

- patrimônio líquido;
- renda mensal;
- reputação;
- garantias disponíveis;
- dívidas existentes;
- risco financeiro;
- histórico de pagamento;
- nível do participante;
- profissionais contratados;
- liquidez dos ativos;
- governança;
- restrições legais;
- comportamento de pagamento.

---

# Estado atual

Status: **parcial**.

## Já existe

A base do crédito patrimonial já aparece no sistema bancário atual por meio de:

- análise de crédito por score;
- uso de patrimônio na composição do score;
- uso de renda na composição do score;
- uso de reputação na composição do score;
- limite sem garantia baseado em patrimônio líquido;
- garantias para ampliar crédito disponível;
- contratos de empréstimo;
- contratos de financiamento;
- cobrança mensal;
- multa por atraso;
- penalidade de reputação;
- bloqueio de crédito em inadimplência.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

## Ainda não existe como sistema próprio

O crédito patrimonial ainda não possui produto dedicado completo.

Ainda não há:

- limite pré-aprovado próprio;
- linha rotativa;
- crédito patrimonial separado de empréstimo comum;
- simulação própria;
- painel específico dedicado além do painel bancário genérico atual;
- cálculo público dedicado de capacidade patrimonial como produto separado;
- histórico visual de uso de crédito;
- alavancagem patrimonial avançada;
- liquidez ponderada por tipo de ativo;
- integração completa com reputação, governança e nível.

---

# Regra atual

A regra atual usa patrimônio, renda e reputação como base para aprovação de crédito.

## Score de crédito

O score atual varia de **0 a 100**.

Composição atual:

| Fator | Peso |
|---|---:|
| Reputação | 30% |
| Renda mensal | 40% |
| Patrimônio | 30% |

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

## Crédito sem garantia

O limite sem garantia é de **30% do patrimônio líquido**.

Esse limite serve como trava contra endividamento excessivo sem colateral.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Crédito com garantia

Quando há garantias, o valor disponível pode aumentar conforme o tipo de crédito:

| Tipo de crédito | Limite sobre garantia |
|---|---:|
| Empréstimos | Até 60% do valor de mercado dos ativos |
| Financiamentos | Até 80% do valor de mercado do ativo financiado |

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]
- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]
- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

---

# Regras operacionais

## Cálculo conceitual

O crédito patrimonial deve considerar:

```text
capacidade_credito =
    patrimonio_liquido * fator_patrimonial
  + renda_mensal * fator_renda
  + valor_garantias * fator_garantia
  + bonus_reputacao
  + bonus_profissionais
  - penalidade_dividas
  - penalidade_inadimplencia
  - penalidade_restricoes
```

Esse cálculo ainda não existe como função pública dedicada, mas partes dele já existem no `BankProcessor`.

## Patrimônio líquido

O patrimônio líquido deve representar a base patrimonial do participante.

Pode incluir:

- caixa;
- terrenos;
- imóveis;
- negócios;
- ativos estratégicos;
- participações futuras;
- investimentos futuros;
- valor líquido após dívidas.

Quanto maior o patrimônio líquido, maior tende a ser a capacidade de crédito.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]]

## Renda mensal

A renda mensal representa capacidade de pagamento recorrente.

Ela deve considerar:

- renda de aluguéis;
- renda de negócios;
- renda de ativos;
- receitas recorrentes;
- maturidade dos ativos;
- demanda regional;
- custos mensais;
- estabilidade do fluxo.

Quanto maior a renda mensal estável, maior a capacidade de pagar parcelas.

Relacionado:

- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]

## Reputação

A reputação deve afetar:

- aprovação de crédito;
- taxa de juros;
- limite disponível;
- risco percebido;
- acesso a linhas especiais;
- acesso a concessões;
- confiança institucional.

Reputação ruim deve reduzir crédito.

Reputação boa deve melhorar condições.

Relacionado:

- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

## Garantias

Garantias aumentam crédito disponível, mas não substituem análise de risco.

Um participante com patrimônio alto, mas renda baixa, ainda pode ser considerado arriscado.

Um participante com boa renda e reputação, mas pouca garantia, pode ter crédito aprovado com limite menor.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Dívidas existentes

Dívidas existentes devem reduzir capacidade de crédito.

Devem ser consideradas:

- saldo devedor total;
- quantidade de contratos ativos;
- parcelas mensais;
- meses em atraso;
- contratos inadimplentes;
- bloqueio de crédito;
- risco de alavancagem excessiva.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

## Profissionais

Profissionais podem melhorar a capacidade de crédito.

No estado atual:

- `especialista_credito` concede `+10` no score;
- `especialista_credito` reduz juros em 10%.

Futuramente, outros profissionais podem afetar:

- organização financeira;
- renegociação;
- risco jurídico;
- governança;
- planejamento patrimonial;
- proteção contra inadimplência.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

---

# Diferença entre crédito patrimonial, empréstimo e financiamento

| Sistema | Função |
|---|---|
| Crédito patrimonial | Mede capacidade geral de tomar crédito com base em patrimônio, renda, reputação e garantias |
| Empréstimo | Produto financeiro de curto/médio prazo que aumenta caixa livre |
| Financiamento | Produto financeiro vinculado à aquisição, construção ou expansão de ativo |

O crédito patrimonial é a **base conceitual**.

Empréstimos e financiamentos são **produtos bancários** que usam essa base.

---

# Produto futuro: linha de crédito patrimonial

Futuramente, o jogo pode ter uma linha própria de crédito patrimonial.

Essa linha funcionaria como crédito pré-aprovado baseado no patrimônio do participante.

## Características possíveis

- limite disponível calculado mensalmente;
- uso parcial do limite;
- juros sobre valor usado;
- garantia patrimonial automática;
- risco de bloqueio em inadimplência;
- renovação mensal;
- redução de limite se patrimônio cair;
- aumento de limite se patrimônio crescer;
- alerta quando alavancagem ficar perigosa.

## Exemplo conceitual

```text
patrimonio_liquido = R$ 1.000.000
limite_patrimonial_base = 30%
credito_sem_garantia = R$ 300.000

garantias_disponiveis = R$ 500.000
fator_garantia = 60%
credito_com_garantia = R$ 300.000

capacidade_total_teorica = R$ 600.000
ajustes_por_score/reputacao/dividas = -R$ 100.000

limite_final_aprovado = R$ 500.000
```

---

# Alavancagem patrimonial

O crédito patrimonial deve permitir crescimento, mas também criar risco.

A alavancagem ocorre quando o participante usa dívida para comprar, construir ou expandir ativos.

## Boa alavancagem

Exemplos:

- financiamento de imóvel com renda mensal suficiente;
- empréstimo para concluir obra rentável;
- crédito para comprar ativo subvalorizado;
- uso de garantia sem comprometer fluxo de caixa.

## Má alavancagem

Exemplos:

- dívida alta sem renda suficiente;
- usar garantia de ativo essencial;
- contrair crédito para cobrir prejuízo recorrente;
- acumular contratos ativos;
- atrasar parcelas;
- comprometer caixa operacional;
- financiar ativo de baixa liquidez.

## Regra futura

O sistema deve calcular indicadores de risco, como:

```text
endividamento_patrimonial = divida_total / patrimonio_liquido

comprometimento_renda = parcelas_mensais / renda_mensal

liquidez_garantias = valor_garantias_liquidas / divida_total
```

Esses indicadores podem afetar:

- aprovação de crédito;
- juros;
- limite;
- notificações;
- reputação;
- risco de falência;
- decisões de NPCs.

---

# Integrações ativas

## BankProcessor

O `BankProcessor` já usa componentes do crédito patrimonial para análise de crédito.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Participantes

Crédito patrimonial depende diretamente dos dados do participante:

- caixa;
- renda mensal;
- patrimônio líquido;
- reputação;
- dívidas;
- restrições;
- ativos;
- contas pendentes.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Empréstimos

Empréstimos usam o crédito patrimonial como base de aprovação e limite.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

Financiamentos usam patrimônio, renda, entrada, garantia e reputação para aprovação.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Garantias

Garantias ampliam limite e reduzem risco, mas não eliminam análise.

Relacionado:

- [[docs/submodulos/bancos_credito/04_garantias|11.4 — Garantias]]

## Análise de risco

A análise de risco transforma os dados patrimoniais em score, faixa de risco e juros.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

## Cobrança

Histórico de cobrança e inadimplência reduz a capacidade patrimonial futura.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Integrações futuras

## NPCs

NPCs devem usar crédito patrimonial para decidir:

- quando tomar empréstimo;
- quando financiar ativo;
- quanto podem alavancar;
- se devem usar garantia;
- quando evitar dívida;
- quando renegociar;
- quando vender ativo para reduzir dívida.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Governança

Governança deve afetar crédito patrimonial por meio de:

- reputação institucional;
- multas;
- pendências legais;
- atrasos tributários;
- restrições;
- bloqueios;
- risco público.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]

## Profissionais

Profissionais podem melhorar ou proteger capacidade de crédito.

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

Crédito patrimonial pode gerar notícias quando houver eventos relevantes:

- grande alavancagem;
- crise de dívida;
- bloqueio de crédito;
- crescimento acelerado por financiamento;
- inadimplência pública;
- recuperação financeira;
- leilão forçado por execução.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

## Interface

A UI deve futuramente exibir:

- score;
- limite estimado;
- crédito disponível;
- garantias livres;
- garantias comprometidas;
- risco de alavancagem;
- comprometimento de renda;
- contratos ativos;
- alertas de inadimplência;
- simulação de crédito.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]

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

Esse arquivo concentra parâmetros usados indiretamente pelo crédito patrimonial:

- score mínimo;
- pesos de risco;
- limite sem garantia;
- limites por garantia;
- juros por faixa de risco;
- prazo máximo;
- penalidades por atraso;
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

Eventos futuros específicos de crédito patrimonial:

| Evento | Uso |
|---|---|
| `patrimonial_credit_limit_updated` | Limite patrimonial recalculado |
| `patrimonial_credit_approved` | Linha patrimonial aprovada |
| `patrimonial_credit_denied` | Linha patrimonial recusada |
| `credit_limit_reduced` | Limite reduzido por risco, dívida ou reputação |
| `credit_limit_increased` | Limite aumentado por patrimônio/renda |
| `leverage_warning` | Alerta de alavancagem perigosa |
| `credit_blocked` | Crédito bloqueado |
| `credit_restored` | Crédito restaurado |

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Regras consolidadas

## Crédito patrimonial é capacidade, não contrato

Crédito patrimonial não é, por si só, uma dívida.

Ele representa a capacidade estimada de tomar crédito.

A dívida só nasce quando o participante contrata:

- empréstimo;
- financiamento;
- linha patrimonial futura;
- refinanciamento;
- renegociação com saldo financiado.

## Patrimônio não significa liquidez

Um participante pode ter patrimônio alto e ainda assim ter pouca capacidade de pagamento se:

- tiver pouca renda mensal;
- tiver caixa baixo;
- possuir ativos de baixa liquidez;
- estiver muito endividado;
- tiver reputação ruim;
- estiver inadimplente;
- tiver ativos bloqueados ou dados em garantia.

## Renda recorrente é essencial

Patrimônio ajuda no limite, mas renda recorrente sustenta parcelas.

O sistema deve evitar aprovar crédito excessivo para participante que tem patrimônio alto, mas renda baixa e caixa frágil.

## Reputação importa

Reputação baixa deve reduzir limite, aumentar juros ou bloquear crédito.

Reputação alta deve melhorar condições, mas não deve ignorar dívida ou falta de caixa.

## Jogador e NPCs

Jogador e NPCs seguem as mesmas regras-base.

NPCs podem variar por personalidade, mas não devem ignorar:

- limite;
- score;
- dívidas;
- garantias;
- inadimplência;
- bloqueio de crédito.

---

# Pendências

- Criar função pública dedicada para calcular limite patrimonial.
- Criar linha de crédito patrimonial pré-aprovada.
- Criar produto de crédito patrimonial separado de empréstimo comum.
- Criar cálculo de liquidez dos ativos.
- Criar cálculo de comprometimento de renda.
- Criar cálculo de endividamento patrimonial.
- Criar alerta de alavancagem perigosa.
- Criar painel de crédito patrimonial.
- Criar simulação de crédito.
- Criar visualização de garantias livres e comprometidas.
- Criar impacto direto de governança e penalidades.
- Criar impacto de contas atrasadas e impostos vencidos.
- Criar IA de uso de crédito patrimonial para NPCs.
- Integrar crédito patrimonial com nível do participante.
- Integrar crédito patrimonial com reputação institucional.
- Integrar com Gazeta para grandes alavancagens e crises de dívida.
- Criar testes específicos para capacidade patrimonial.

---

# Critério de conclusão

Status atual: **parcial**.

Critérios já atendidos indiretamente:

- patrimônio influencia score;
- renda influencia score;
- reputação influencia score;
- garantias influenciam limite;
- limite sem garantia existe;
- contratos bancários usam análise de crédito;
- cobrança e inadimplência afetam crédito;
- especialista de crédito afeta score e juros.

Critérios futuros para conclusão:

- cálculo explícito de capacidade patrimonial;
- produto próprio de crédito patrimonial;
- limite pré-aprovado;
- linha rotativa ou linha patrimonial;
- simulação de alavancagem;
- cálculo de liquidez;
- cálculo de comprometimento de renda;
- cálculo de endividamento patrimonial;
- UI dedicada;
- integração com NPCs;
- integração completa com governança;
- integração com Gazeta;
- testes automatizados específicos.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura atual indireta:

- score com patrimônio;
- score com renda;
- score com reputação;
- limite com garantia;
- limite sem garantia;
- aprovação/reprovação de crédito;
- bloqueio por inadimplência;
- efeitos de especialista.

Cobertura futura:

- cálculo explícito de capacidade patrimonial;
- atualização de limite patrimonial;
- redução por dívida;
- redução por inadimplência;
- redução por baixa liquidez;
- aumento por renda/patrimônio;
- linha pré-aprovada;
- comprometimento de renda;
- endividamento patrimonial;
- comportamento de NPCs usando crédito patrimonial.

---

# Status

| Área | Status |
|---|---|
| Conceito de crédito patrimonial | Parcial |
| Patrimônio no score | Implementado |
| Renda no score | Implementado |
| Reputação no score | Implementado |
| Limite sem garantia | Implementado |
| Garantias ampliando limite | Parcial funcional |
| Contratos usando análise patrimonial | Implementado |
| Cobrança afetando crédito futuro | Parcial funcional |
| Especialista de crédito | Implementado |
| Produto dedicado de crédito patrimonial | Pendente |
| Linha pré-aprovada | Pendente |
| Linha rotativa | Pendente |
| Cálculo explícito de capacidade | Pendente |
| Cálculo de liquidez | Pendente |
| Cálculo de comprometimento de renda | Pendente |
| Cálculo de endividamento patrimonial | Pendente |
| UI dedicada | Pendente |
| IA de NPC para crédito patrimonial | Pendente |
| Gazeta sobre alavancagem patrimonial | Pendente/parcial |

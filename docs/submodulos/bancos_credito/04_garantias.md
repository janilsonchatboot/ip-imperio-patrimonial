---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 11
submodulo: 11.4
submodulo_nome: Garantias
documento_normativo: true
implementacao: ativa_mvp
---

# Submódulo 11.4 — Garantias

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
- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]
- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

---

# Objetivo

Definir as regras de **garantias de crédito** usadas pelo Banco IP Patrimônio.

Garantias são ativos dados como segurança para empréstimos e financiamentos. Elas reduzem o risco do banco, aumentam o limite de crédito possível e, futuramente, poderão ser executadas em caso de inadimplência prolongada.

---

# Estado atual

Status: **parcial funcional / MVP implementado**.

Implementado via:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]

Atualmente, garantias já influenciam:

- análise de crédito;
- limite máximo aprovado;
- aprovação ou reprovação;
- exposição financeira do participante;
- risco da operação.

A execução real da garantia ainda é pendência futura.

---

# Regras implementadas

## Empréstimos

- Empréstimos podem usar ativos dados como garantia.
- O limite com garantia considera até **60% do valor de mercado** dos ativos informados.
- Ativos são enviados no momento da solicitação pelo array `guarantee_assets`.
- A garantia aumenta a capacidade de crédito, mas não elimina a análise de risco.

Relacionado:

- [[docs/submodulos/bancos_credito/02_emprestimos|11.2 — Empréstimos]]

## Financiamentos

- Financiamentos usam normalmente o próprio imóvel ou ativo financiado como garantia.
- A garantia considerada pode chegar a **80% do valor de mercado** do ativo financiado.
- O ativo financiado deve futuramente ficar marcado como vinculado ao contrato.
- O ativo financiado deve futuramente poder ser executado em caso de inadimplência grave.

Relacionado:

- [[docs/submodulos/bancos_credito/03_financiamentos|11.3 — Financiamentos]]

## Crédito sem garantia

- O limite sem garantia é de **30% do patrimônio líquido**.
- Esse limite serve como proteção contra alavancagem excessiva sem colateral.
- Crédito sem garantia deve ser mais restrito do que crédito garantido.
- Crédito sem garantia deve depender mais fortemente de renda, patrimônio e reputação.

Relacionado:

- [[docs/submodulos/bancos_credito/05_credito_patrimonial|11.5 — Crédito Patrimonial]]

---

# Tipos de ativos que podem virar garantia

No MVP, a garantia é tratada de forma simples.

Na versão completa, os seguintes ativos poderão ser usados como garantia:

- terrenos;
- imóveis construídos;
- negócios;
- obras em andamento com valor reconhecido;
- participação societária;
- ativos estratégicos;
- recebíveis futuros;
- concessões, quando permitido pela regra institucional.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]

---

# Regras operacionais

## Valor de mercado

O valor da garantia deve ser calculado com base no valor de mercado do ativo.

Esse valor pode ser afetado por:

- classe do terreno;
- localização;
- vocação regional;
- demanda;
- estado físico;
- receita mensal;
- maturidade do negócio;
- reputação do ativo;
- risco institucional;
- liquidez do ativo;
- situação legal;
- existência de dívidas anteriores.

Relacionado:

- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_populacao_demanda|Regras de População e Demanda]]

## Limite com garantia

A garantia não significa que o banco empresta 100% do valor do ativo.

Regras atuais:

| Tipo de crédito | Percentual máximo sobre garantia |
|---|---:|
| Empréstimo | 60% |
| Financiamento | 80% |
| Sem garantia | 30% do patrimônio líquido |

## Risco

Garantias reduzem risco, mas não eliminam inadimplência.

Mesmo com garantia, o participante ainda deve ser analisado por:

- renda;
- patrimônio;
- reputação;
- dívidas existentes;
- histórico de atraso;
- limite de contratos ativos;
- presença de profissional especialista;
- bloqueio de crédito;
- perfil de risco.

Relacionado:

- [[docs/submodulos/bancos_credito/06_analise_risco|11.6 — Análise de Risco]]

## Liquidez

Nem toda garantia deve ter o mesmo peso.

Ativos com alta liquidez devem ser mais úteis como garantia.

Ativos com baixa liquidez devem sofrer desconto maior.

Exemplos futuros:

| Ativo | Liquidez sugerida | Observação |
|---|---|---|
| Terreno bem localizado | Alta | Fácil de leiloar |
| Imóvel comercial alugado | Alta/média | Tem fluxo de renda |
| Negócio maduro | Média | Depende da operação |
| Obra em andamento | Baixa/média | Valor depende do estágio |
| Participação societária | Média/baixa | Depende do mercado |
| Concessão pública | Restrita | Depende de regra institucional |

---

# Execução de garantias

## Estado atual

Execução de garantia: **pendente**.

No MVP atual, a garantia ajuda a aprovar ou limitar crédito, mas ainda não há retomada automática de ativo.

## Regra futura

Em caso de inadimplência prolongada, o sistema poderá:

1. marcar contrato como inadimplente;
2. notificar o participante;
3. aplicar multa e penalidade reputacional;
4. iniciar cobrança severa;
5. executar garantia;
6. mover o ativo para leilão forçado;
7. liquidar parte ou todo o saldo devedor com o resultado do leilão.

Relacionado:

- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_governanca|Regras de Governança]]

---

# Travamento de garantia

Status: **pendente**.

Futuramente, todo ativo usado como garantia deve ser marcado como vinculado a contrato.

Enquanto houver saldo devedor, o ativo deve:

- ficar marcado como garantia ativa;
- registrar `contract_id` associado;
- não poder ser vendido livremente;
- não poder ser usado simultaneamente como garantia acima do limite permitido;
- ser liberado após quitação;
- ser executável em inadimplência grave.

## Campos futuros sugeridos

```gdscript
{
	"asset_id": asset_id,
	"guarantee_locked": true,
	"guarantee_contract_id": contract_id,
	"guarantee_value": guarantee_value,
	"guarantee_ratio": guarantee_ratio,
	"locked_at_month": month,
	"locked_at_year": year
}
```

---

# Integrações ativas

## BankProcessor

Responsável por:

- receber ativos em `guarantee_assets`;
- calcular limite de crédito;
- aplicar percentual de garantia;
- validar crédito com base em patrimônio e colateral;
- diferenciar empréstimo, financiamento e crédito sem garantia.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Participantes

Garantias dependem dos ativos e patrimônio do participante.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Terrenos e ativos

Garantias patrimoniais dependem de ativos físicos e negócios.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]]

## NPCs

NPCs devem usar garantias pelas mesmas regras-base do jogador.

A personalidade pode afetar:

- disposição para oferecer garantia;
- tolerância a alavancagem;
- preferência por crédito garantido;
- risco de inadimplência;
- prioridade de preservar ativos estratégicos;
- propensão a refinanciar ou renegociar.

NPCs não devem ignorar regras de garantia.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Profissionais

Profissionais podem futuramente afetar garantias.

Exemplos:

- especialista de crédito melhora aprovação;
- contador melhora organização financeira;
- advogado reduz risco em execução;
- gestor patrimonial ajuda a escolher melhores garantias.

Relacionado:

- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]

## Leilões

A execução de garantia deve futuramente se integrar ao sistema de leilões.

Casos esperados:

- leilão forçado de imóvel;
- venda de ativo dado como garantia;
- liquidação de dívida;
- disputa por ativo retomado;
- notícia na Gazeta quando o ativo for relevante.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]

## Governança e penalidades

Garantias executadas, inadimplência grave e fraudes financeiras devem se conectar com governança.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/regras/regras_governanca|Regras de Governança]]

## Gazeta

Eventos de garantia podem futuramente virar notícia quando forem relevantes.

Exemplos:

- grande ativo usado como garantia;
- garantia executada;
- imóvel de NPC indo a leilão forçado;
- crise financeira de participante;
- recuperação judicial futura;
- bloqueio de crédito público.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/credit_rules.csv|Godot — credit_rules.csv]]
- [[data/balance/credit_rules.csv|credit_rules.csv]]

Esse arquivo concentra parâmetros de balanceamento relacionados a garantias, como:

- percentual máximo de garantia para empréstimos;
- percentual máximo de garantia para financiamentos;
- limite sem garantia;
- score mínimo;
- juros por risco;
- entrada mínima;
- penalidades por atraso;
- bônus de especialista.

---

# Eventos esperados

## Eventos atuais ou relacionados

- `credit_analysis_completed`;
- `loan_granted`;
- `financing_granted`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_defaulted`;
- `monthly_collection_processed`.

## Eventos futuros de garantia

| Evento | Uso |
|---|---|
| `guarantee_locked` | Garantia travada em contrato |
| `guarantee_released` | Garantia liberada após quitação |
| `guarantee_foreclosed` | Garantia executada |
| `forced_auction_started` | Leilão forçado iniciado |
| `guarantee_sale_completed` | Garantia liquidada em venda/leilão |
| `debt_partially_settled_by_guarantee` | Dívida parcialmente abatida |
| `debt_fully_settled_by_guarantee` | Dívida quitada com garantia |

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Regras consolidadas

## Garantia não é pagamento

Uma garantia não reduz automaticamente a dívida.

Ela apenas serve como segurança do contrato.

A dívida só deve ser reduzida quando houver:

- pagamento de parcela;
- quitação;
- renegociação com abatimento;
- execução da garantia;
- venda/leilão do ativo garantido.

## Garantia não elimina risco

Mesmo com garantia, o participante pode ser recusado por:

- score baixo;
- crédito bloqueado;
- inadimplência anterior;
- contratos ativos em excesso;
- renda insuficiente;
- reputação muito ruim;
- garantia de baixa liquidez;
- risco institucional.

## Garantia deve ser auditável

Todo contrato com garantia deve permitir rastrear:

- qual ativo foi dado como garantia;
- valor considerado;
- percentual aplicado;
- contrato associado;
- status da garantia;
- liberação ou execução futura.

## Jogador e NPCs

Jogador e NPCs seguem as mesmas regras-base.

Diferenças futuras podem vir de:

- personalidade;
- reputação;
- nível;
- profissionais;
- estratégia;
- histórico de crédito;
- perfil de risco.

---

# Pendências

- Travar ativos dados como garantia.
- Impedir venda livre de ativo garantido.
- Permitir substituição de garantia.
- Liberar garantia após quitação.
- Executar garantia em inadimplência grave.
- Integrar execução com leilão forçado.
- Criar leilão forçado de garantia.
- Liquidar saldo devedor com valor arrecadado.
- Tratar saldo residual após venda da garantia.
- Tratar valor excedente após quitação da dívida.
- Criar UI para seleção de garantia.
- Criar UI de contratos com garantia.
- Mostrar ativos comprometidos.
- Mostrar percentual de garantia usado.
- Mostrar risco da operação.
- Criar notificações de garantia travada/liberada/executada.
- Criar notícias da Gazeta para execução de garantias relevantes.
- Criar testes específicos de travamento, liberação e execução de garantia.
- Integrar garantias com governança e penalidades.
- Integrar garantias com reputação institucional.

---

# Critério de conclusão

Status atual: **parcial funcional conforme MVP**.

Critérios já atendidos:

- garantias aceitas na análise de crédito;
- garantias afetam limite aprovado;
- empréstimos consideram garantia até 60%;
- financiamentos consideram garantia até 80%;
- crédito sem garantia possui limite reduzido;
- integração com `BankProcessor`;
- integração com participantes;
- integração com empréstimos;
- integração com financiamentos;
- documentação atualizada.

Critérios futuros para versão completa:

- travamento de garantia;
- impedimento de venda do ativo garantido;
- liberação após quitação;
- execução por inadimplência;
- leilão forçado;
- abatimento da dívida;
- saldo residual;
- excedente de venda;
- UI de garantias;
- notificações;
- Gazeta;
- testes automatizados.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura esperada:

- empréstimo com garantia;
- empréstimo sem garantia;
- financiamento com ativo financiado;
- cálculo de limite por garantia;
- limite sem garantia;
- reprovação por limite insuficiente;
- aprovação com garantia adequada;
- integração com score;
- integração com especialista de crédito;
- integração com contratos.

Cobertura futura:

- travamento de garantia;
- liberação de garantia;
- execução de garantia;
- leilão forçado;
- abatimento de dívida;
- venda de ativo garantido bloqueada;
- substituição de garantia.

---

# Status

| Área | Status |
|---|---|
| Garantias no módulo bancário | Parcial funcional |
| `guarantee_assets` | Implementado |
| Limite com garantia para empréstimos | Implementado |
| Limite com garantia para financiamentos | Implementado |
| Limite sem garantia | Implementado |
| Garantia influenciando aprovação | Implementado |
| Garantia influenciando limite | Implementado |
| Integração com empréstimos | Implementado |
| Integração com financiamentos | Implementado |
| Integração com análise de risco | Parcial funcional |
| Integração com NPCs | Parcial funcional |
| Travamento de ativo garantido | Pendente |
| Impedir venda de garantia | Pendente |
| Liberação após quitação | Pendente |
| Substituição de garantia | Pendente |
| Execução de garantia | Pendente |
| Leilão forçado | Pendente |
| Abatimento de dívida por garantia | Pendente |
| UI de garantias | Pendente |
| Notificações de garantia | Pendente |
| Gazeta sobre garantias | Pendente/parcial |
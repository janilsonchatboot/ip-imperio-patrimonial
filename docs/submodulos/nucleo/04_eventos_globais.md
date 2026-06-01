---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.4
submodulo_nome: Eventos Globais
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.4 — Eventos Globais

## Módulo pai

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/submodulos/nucleo/_index|Submódulos — Módulo 1]]

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]

## Submódulos relacionados

- [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e Tempo do Jogo]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Disparar eventos de alto nível que representam acontecimentos importantes do jogo e permitem integração entre módulos.

Eventos globais servem para:

- desacoplar sistemas;
- avisar outros módulos sobre mudanças relevantes;
- alimentar notificações;
- alimentar Gazeta;
- registrar acontecimentos técnicos;
- facilitar testes;
- permitir depuração;
- permitir reação da UI;
- organizar comunicação entre sistemas sem criar dependência direta excessiva.

---

# Implementação atual

Status: **parcial funcional**.

Eventos são emitidos principalmente por:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|EventBus]]
- processadores de domínio chamados pelo `GameState`.

O barramento técnico fica em:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]

---

# Regra oficial

Eventos globais devem representar acontecimentos relevantes do jogo.

O padrão esperado é:

```text
Módulo/processador executa regra
→ GameState aplica resultado quando necessário
→ EventBus emite evento
→ UI, NotificationManager, Gazeta ou outros módulos reagem
```

Eventos não devem carregar lógica pesada.

Eles devem carregar apenas dados suficientes para que outros sistemas reajam.

---

# Eventos já emitidos ou registrados

## Eventos de estado do jogo

| Evento | Função |
|---|---|
| `game_started` | Indica início de nova partida |
| `game_loaded` | Indica carregamento de jogo salvo |
| `day_started` | Emitido no início de `GameState.advance_day()` |
| `day_ended` | Emitido ao final de `GameState.advance_day()` |
| `month_processed` | Emitido após fechamento mensal |
| `year_started` | Emitido após virada de ano |

## Eventos de terrenos, lotes e construções

| Evento | Função |
|---|---|
| `lot_purchased` | Indica compra de lote |
| `construction_started` | Indica início de construção |
| `construction_progress_updated` | Indica avanço de obra |
| `building_constructed` | Indica obra concluída |
| `lot_visual_state_changed` | Indica alteração visual persistida no lote |

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]

## Eventos de leilão

| Evento | Função |
|---|---|
| `public_land_auction_started` | Indica abertura de leilão público imperial |
| `auction_bid_placed` | Indica lance registrado |
| `npc_auction_bids_processed` | Indica processamento de lances de NPCs |
| `auction_deadlines_processed` | Indica processamento de prazos de leilões |
| `auction_finalized` | Indica encerramento/liquidação de leilão |

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]

## Eventos de NPCs

| Evento | Função |
|---|---|
| `npc_simple_actions_processed` | Indica execução de ações simples de NPCs |

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

## Eventos de população, demanda e receita

| Evento | Função |
|---|---|
| `regional_population_updated` | Indica atualização de população/demanda regional |
| `asset_revenues_recalculated` | Indica recálculo de receitas dos ativos |

Relacionado:

- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]

## Eventos de contas, governança e economia

| Evento | Função |
|---|---|
| `pending_bills_generated` | Indica geração de contas pendentes |
| `bills_paid` | Indica pagamento de contas |
| `month_processed` | Indica fechamento mensal concluído |

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

## Eventos bancários e de crédito

| Evento | Função |
|---|---|
| `loan_granted` | Indica concessão de empréstimo |
| `financing_granted` | Indica concessão de financiamento |
| `loan_installment_paid` | Indica parcela paga |
| `loan_installment_missed` | Indica parcela não paga |
| `loan_paid_off` | Indica contrato quitado |
| `loan_defaulted` | Indica inadimplência grave |
| `loan_late_fee_applied` | Indica aplicação de multa por atraso |
| `credit_analysis_completed` | Indica análise de crédito concluída |
| `monthly_collection_processed` | Indica cobrança mensal processada |

Relacionado:

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/submodulos/bancos_credito/01_banco_ip_patrimonio|11.1 — Banco IP Patrimônio]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Eventos da Gazeta

| Evento | Função |
|---|---|
| `gazeta_news_published` | Indica publicação de notícia na Gazeta |

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Separação entre eventos técnicos e narrativos

## Eventos técnicos

Eventos técnicos existem para comunicação interna, testes, UI e depuração.

Exemplos:

- `day_started`;
- `day_ended`;
- `month_processed`;
- `auction_deadlines_processed`;
- `asset_revenues_recalculated`;
- `monthly_collection_processed`.

## Eventos narrativos

Eventos narrativos representam acontecimentos visíveis ao jogador, com potencial de virar notificação, manchete ou fala pública.

Exemplos:

- `auction_finalized`;
- `building_constructed`;
- `loan_defaulted`;
- `gazeta_news_published`;
- futura falência de NPC;
- futura execução de garantia;
- futura conquista de título.

## Regra

Nem todo evento técnico deve virar notícia.

Nem toda notícia precisa ser evento técnico bruto.

A Gazeta e o NotificationManager devem filtrar eventos conforme relevância.

Relacionado:

- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]

---

# Payload padrão recomendado

Todo evento global deve, sempre que possível, carregar um payload em `Dictionary`.

Formato recomendado:

```gdscript
{
	"event_id": "nome_do_evento",
	"source_module": "modulo_origem",
	"day": day,
	"month": month,
	"year": year,
	"participant_id": participant_id,
	"target_id": target_id,
	"severity": "info",
	"message": "Texto curto opcional",
	"data": {}
}
```

## Campos recomendados

| Campo | Função |
|---|---|
| `event_id` | Nome do evento |
| `source_module` | Módulo de origem |
| `day` | Dia do jogo |
| `month` | Mês do jogo |
| `year` | Ano do jogo |
| `participant_id` | Jogador ou NPC afetado |
| `target_id` | Lote, contrato, ativo, notícia ou objeto afetado |
| `severity` | Importância do evento |
| `message` | Texto curto opcional |
| `data` | Dados específicos do evento |

## Níveis de severidade sugeridos

| Severidade | Uso |
|---|---|
| `debug` | Depuração técnica |
| `info` | Evento normal |
| `success` | Evento positivo |
| `warning` | Atenção ou risco |
| `error` | Falha ou penalidade |
| `critical` | Evento grave, falência, execução ou bloqueio |

---

# Exemplos de payload

## `month_processed`

```gdscript
{
	"event_id": "month_processed",
	"source_module": "nucleo",
	"month": month,
	"year": year,
	"cash_before": cash_before,
	"cash_after": cash_after,
	"income_detail": income_detail,
	"expense_detail": expense_detail,
	"pending_bills_generated": pending_bills_generated,
	"pending_bills_total": pending_bills_total,
	"bank_collection": bank_collection_result,
	"npc_results": npc_results,
	"net_result": net_result
}
```

## `auction_finalized`

```gdscript
{
	"event_id": "auction_finalized",
	"source_module": "leiloes",
	"month": month,
	"year": year,
	"auction_id": auction_id,
	"lot_id": lot_id,
	"winner_id": winner_id,
	"final_bid": final_bid,
	"auction_type": auction_type
}
```

## `loan_defaulted`

```gdscript
{
	"event_id": "loan_defaulted",
	"source_module": "bancos_credito",
	"month": month,
	"year": year,
	"participant_id": participant_id,
	"contract_id": contract_id,
	"missed_months": missed_months,
	"severity": "warning"
}
```

## `gazeta_news_published`

```gdscript
{
	"event_id": "gazeta_news_published",
	"source_module": "gazeta",
	"month": month,
	"year": year,
	"news_id": news_id,
	"title": title,
	"category": category,
	"importance": importance
}
```

---

# Integrações atuais

## GameState

O [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]] é o principal orquestrador que chama processadores e emite eventos de alto nível.

Relacionado:

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]

## EventBus

O [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|EventBus]] centraliza inscrição, emissão e distribuição de eventos.

Relacionado:

- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

## NotificationManager

O NotificationManager deve transformar eventos relevantes em notificações visíveis ao jogador.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]

## Gazeta

A Gazeta pode transformar eventos relevantes em notícias.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

## UI

A interface deve reagir a eventos para atualizar painéis, HUD, listas e feedback visual.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

---

# Módulos afetados por eventos globais

| Módulo | Uso dos eventos |
|---|---|
| [[docs/modulos/nucleo|Módulo 1 — Núcleo]] | Origem dos eventos de ciclo e orquestração |
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Caixa, patrimônio, contas, reputação e restrições |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Compra, construção, visual e conclusão de obras |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Atualização regional e demanda |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Receita e maturidade dos ativos |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Crédito, parcelas, atraso e inadimplência |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Lances, prazos e finalização |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Reações, rivalidade, ações e competição |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, multas e penalidades |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Mudanças de reputação e consequências |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias automáticas e narrativas |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas visíveis ao jogador |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Atualização de HUD, painéis e feedback visual |

---

# Pendências

- Criar catálogo oficial de eventos.
- Definir payload padrão para cada evento.
- Padronizar nomes dos eventos.
- Separar eventos técnicos de eventos narrativos.
- Expandir histórico de eventos para depuração.
- Definir quais eventos viram notificação.
- Definir quais eventos viram notícia da Gazeta.
- Definir severidade padrão por evento.
- Criar lista oficial de eventos do MVP.
- Criar testes para eventos essenciais.
- Garantir que eventos não criem acoplamento excessivo entre módulos.
- Registrar origem, data e participante afetado nos eventos principais.
- Criar ferramenta ou painel de debug para eventos, se necessário.

---

# Critério de conclusão

O submódulo estará completo quando houver:

- catálogo oficial de eventos;
- payload padronizado por evento;
- separação entre eventos técnicos e narrativos;
- histórico mínimo rastreável;
- integração clara com `EventBus`;
- integração com notificações;
- integração com Gazeta;
- testes para eventos essenciais;
- documentação atualizada sempre que novo evento for criado.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd|test_ui_panels.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| `game_started` | Implementado |
| `game_loaded` | Implementado |
| `day_started` | Implementado |
| `day_ended` | Implementado |
| `month_processed` | Implementado |
| `year_started` | Implementado |
| Eventos de lotes | Parcial funcional |
| Eventos de construção | Parcial funcional |
| Eventos de leilão | Parcial funcional |
| Eventos de NPCs | Parcial |
| Eventos de população/demanda | Parcial funcional |
| Eventos de crédito/cobrança | Parcial funcional |
| Eventos da Gazeta | Parcial funcional |
| Catálogo oficial de eventos | Pendente |
| Payload padronizado | Pendente |
| Histórico de eventos | Pendente/parcial |
| Separação técnica/narrativa | Pendente |
| Painel/debug de eventos | Pendente |

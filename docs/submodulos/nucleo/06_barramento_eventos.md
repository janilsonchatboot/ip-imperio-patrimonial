---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.6
submodulo_nome: Barramento de Eventos entre Módulos
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.6 — Barramento de Eventos entre Módulos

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
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Permitir comunicação entre módulos sem acoplamento direto.

O barramento de eventos deve permitir que um sistema comunique acontecimentos relevantes sem precisar conhecer diretamente quem vai reagir ao evento.

Exemplo:

```text
Leilão finalizado
→ EventBus.emit("auction_finalized", data)
→ NotificationManager pode mostrar alerta
→ Gazeta pode publicar notícia
→ UI pode atualizar painel
→ NPCs podem reagir futuramente
```

---

# Implementação atual

Status: **parcial funcional**.

Arquivo principal:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]

Autoload registrado:

- `EventBus`

Funções ativas:

| Função | Responsabilidade |
|---|---|
| `subscribe(event_name, listener)` | Inscreve um listener em um evento |
| `unsubscribe(event_name, listener)` | Remove inscrição de listener |
| `emit(event_name, data)` | Emite evento com payload |
| `get_event_history()` | Retorna histórico técnico dos eventos emitidos |
| `clear_event_history()` | Limpa histórico técnico dos eventos |

---

# Regras ativas

- Evita inscrição duplicada do mesmo listener.
- Registra histórico técnico simples dos eventos emitidos.
- Permite comunicação entre módulos por nome de evento.
- Usa payload em `Dictionary` para transportar dados do evento.
- Deve ser usado para eventos globais, notificações, Gazeta, UI e integração modular.
- Não deve conter regra de negócio pesada.
- Não deve decidir consequências econômicas, visuais ou narrativas sozinho.

---

# Regra oficial

O `EventBus` deve ser o canal principal para comunicação desacoplada entre módulos.

Padrão esperado:

```text
Processador/módulo executa regra
→ GameState aplica resultado se necessário
→ EventBus emite evento
→ módulos interessados reagem
```

O barramento não deve substituir processadores de domínio.

Ele apenas distribui eventos.

---

# Separação de responsabilidades

## EventBus

Deve fazer:

- registrar listeners;
- remover listeners;
- emitir eventos;
- evitar duplicidade de inscrição;
- guardar histórico técnico simples;
- distribuir payload para inscritos.

Não deve fazer:

- calcular economia;
- decidir resultado de leilão;
- alterar caixa diretamente;
- alterar reputação diretamente;
- construir notícia completa sozinho;
- aplicar multa;
- executar garantia;
- modificar UI diretamente.

## GameState

Deve orquestrar emissão de eventos de alto nível.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## Processadores de domínio

Devem calcular regras específicas e devolver resultados.

Exemplos:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|EconomyProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|AuctionProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|ConstructionProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|AssetRevenueProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|GovernanceProcessor]]

---

# Eventos relacionados

Este submódulo se conecta diretamente ao catálogo de eventos globais.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]

## Eventos de ciclo

- `game_started`
- `game_loaded`
- `day_started`
- `day_ended`
- `month_processed`
- `year_started`

## Eventos econômicos e de contas

- `pending_bills_generated`
- `bills_paid`
- `month_processed`

## Eventos bancários

- `loan_granted`
- `financing_granted`
- `loan_installment_paid`
- `loan_installment_missed`
- `loan_paid_off`
- `loan_defaulted`
- `loan_late_fee_applied`
- `credit_analysis_completed`
- `monthly_collection_processed`

## Eventos de leilão

- `public_land_auction_started`
- `auction_bid_placed`
- `npc_auction_bids_processed`
- `auction_deadlines_processed`
- `auction_finalized`

## Eventos de terrenos e construções

- `lot_purchased`
- `construction_started`
- `construction_progress_updated`
- `building_constructed`
- `lot_visual_state_changed`

## Eventos de população, demanda e receita

- `regional_population_updated`
- `asset_revenues_recalculated`

## Eventos de NPCs

- `npc_simple_actions_processed`

## Eventos da Gazeta

- `gazeta_news_published`

---

# Payload recomendado

Todo evento deve transportar dados suficientes para depuração, UI, notificações, Gazeta e testes.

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

## Campos principais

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
| `data` | Dados específicos |

## Severidade sugerida

| Severidade | Uso |
|---|---|
| `debug` | Depuração técnica |
| `info` | Evento normal |
| `success` | Evento positivo |
| `warning` | Atenção, risco ou atraso |
| `error` | Falha ou penalidade |
| `critical` | Evento grave, falência, execução ou bloqueio |

---

# Integrações atuais

## GameState

`GameState` usa o barramento para emitir eventos globais e eventos de módulos durante o ciclo do jogo.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]

## Gazeta

A Gazeta já escuta eventos para gerar notícias automáticas.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

## NotificationManager

Notificações devem reagir a eventos relevantes para informar o jogador.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]

## UI

Painéis e HUD podem reagir a eventos para atualizar estado visual sem acoplamento direto ao processador que emitiu o evento.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Integrações futuras

Módulos futuros devem ouvir eventos sem depender diretamente do emissor.

Exemplos:

| Módulo | Reação esperada |
|---|---|
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Exibir alertas, toasts e avisos |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Publicar notícias relevantes |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Reagir a disputas, rivalidade e mercado |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Ajustar reputação por eventos relevantes |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Responder a obrigações e penalidades |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Atualizar painéis e HUD |

---

# Histórico de eventos

O `EventBus` já possui histórico técnico simples dos eventos emitidos.

Funções relacionadas:

- `get_event_history()`
- `clear_event_history()`

## Uso do histórico

O histórico pode ser usado para:

- depuração;
- testes;
- diagnóstico de eventos;
- auditoria de fluxo;
- suporte a notificações futuras;
- inspeção de comportamento em ciclos longos.

## Regra futura

A política de histórico deve definir:

- limite máximo de eventos mantidos;
- se o histórico é salvo ou apenas runtime;
- se eventos técnicos e narrativos ficam juntos ou separados;
- se eventos críticos devem ser persistidos;
- se eventos podem alimentar relatório mensal/anual.

---

# Padrão de inscrição

Exemplo conceitual:

```gdscript
func _ready() -> void:
	EventBus.subscribe("auction_finalized", Callable(self, "_on_auction_finalized"))

func _exit_tree() -> void:
	EventBus.unsubscribe("auction_finalized", Callable(self, "_on_auction_finalized"))

func _on_auction_finalized(data: Dictionary) -> void:
	# Reagir ao evento
	pass
```

## Regra

Todo listener que se inscreve deve remover inscrição quando não precisar mais ouvir o evento, especialmente elementos de UI que podem ser destruídos/recriados.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

---

# Módulos relacionados

| Módulo | Relação com EventBus |
|---|---|
| [[docs/modulos/nucleo|Módulo 1 — Núcleo]] | Origem dos eventos de ciclo e orquestração |
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Reage a economia, reputação, dívidas e restrições |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Eventos de compra, obra e estado visual |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Eventos de demanda e população |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Eventos de receita e maturidade |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Eventos de crédito, parcela, atraso e inadimplência |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Eventos de abertura, lance, prazo e finalização |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Reações, rivalidade, parceria e ações |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, multas e penalidades |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Ajustes de reputação e relacionamento |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias automáticas |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas visíveis |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Atualização de HUD e painéis |

---

# Pendências

- Definir nomes oficiais de eventos.
- Criar catálogo oficial de eventos.
- Criar testes para múltiplos listeners.
- Criar testes para cancelamento de inscrição.
- Criar testes para evitar inscrição duplicada.
- Definir política de retenção do histórico de eventos.
- Definir se histórico será persistido ou apenas runtime.
- Definir payload padrão por evento.
- Separar eventos técnicos de eventos narrativos.
- Definir quais eventos geram notificações.
- Definir quais eventos geram notícias da Gazeta.
- Criar severidade padrão por evento.
- Criar ferramenta/painel de debug de eventos, se necessário.
- Garantir que listeners de UI removam inscrição corretamente.

---

# Critério de conclusão

O submódulo estará completo quando suportar comunicação modular confiável, testada e com eventos padronizados.

Critérios mínimos:

- `subscribe()` testado;
- `unsubscribe()` testado;
- `emit()` testado;
- múltiplos listeners testados;
- prevenção de inscrição duplicada testada;
- histórico de eventos documentado;
- payload padrão definido;
- catálogo oficial de eventos criado;
- separação técnica/narrativa definida;
- integração com notificações documentada;
- integração com Gazeta documentada;
- política de retenção do histórico definida.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd|test_ui_panels.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| Autoload `EventBus` | Implementado |
| `subscribe()` | Implementado |
| `unsubscribe()` | Implementado |
| `emit()` | Implementado |
| `get_event_history()` | Implementado |
| `clear_event_history()` | Implementado |
| Prevenção de inscrição duplicada | Implementado |
| Histórico técnico simples | Implementado |
| Eventos globais básicos | Implementado |
| Integração com GameState | Implementado |
| Integração com Gazeta | Parcial funcional |
| Integração com NotificationManager | Parcial funcional |
| Catálogo oficial de eventos | Pendente |
| Payload padronizado por evento | Pendente |
| Política de retenção do histórico | Pendente |
| Testes de múltiplos listeners | Pendente |
| Testes de unsubscribe | Pendente |

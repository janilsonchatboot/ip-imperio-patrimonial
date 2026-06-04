---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.7
submodulo_nome: Sistema de Salvamento e Carregamento
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.7 — Sistema de Salvamento e Carregamento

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
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

---

# Responsabilidade

Persistir e restaurar o estado do jogo.

O sistema de salvamento e carregamento deve permitir que uma partida seja interrompida e retomada mantendo:

- data atual;
- jogador;
- NPCs;
- participantes;
- caixa;
- patrimônio;
- renda mensal;
- mapa;
- lotes;
- ativos;
- construções;
- leilões;
- dívidas;
- contas pendentes;
- notícias da Gazeta;
- estado econômico relevante;
- progresso do MVP.

---

# Implementação atual

Status: **parcial funcional**.

Arquivos principais:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

Autoload registrado:

- `Persistence`

---

# Dados salvos atualmente

O save atual registra:

- dia;
- mês;
- ano;
- participante jogador completo;
- NPCs;
- participantes;
- mapa/lotes;
- leilões;
- notícias da Gazeta;
- campos legados de caixa, patrimônio e renda mensal do jogador.

## Dados econômicos relevantes

O estado salvo deve preservar os dados necessários para continuar o ciclo econômico, incluindo:

- caixa;
- patrimônio líquido;
- renda mensal;
- ativos;
- dívidas;
- contas pendentes;
- reputação;
- restrições;
- histórico mínimo de transações, quando disponível.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

---

# Autosave

O sistema já possui autosave mensal.

## Configurações atuais

| Campo | Tipo | Padrão | Função |
|---|---|---|---|
| `GameState.autosave_enabled` | `bool` | `true` | Liga/desliga autosave |
| `GameState.autosave_path` | `String` | `"user://autosave.json"` | Caminho do arquivo de autosave |

## Regra atual

- Autosave ocorre automaticamente na virada de cada mês.
- O autosave é executado dentro de `GameState.advance_day()`, no bloco de virada mensal.
- Pode ser desabilitado via script se necessário.

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

---

# Integrações ativas

## GameState

`GameState` é o orquestrador do save/load. A montagem e hidratação estrutural do snapshot ficam em `GameStateSnapshotProcessor`, mantendo o autoload como fachada fina.

Métodos relacionados:

- `GameState.save_game()`;
- `GameState.load_game()`.

Regras atuais:

- `save_game()` chama `Persistence.save_json()`;
- `load_game()` chama `Persistence.load_json()`;
- `get_state_snapshot()` chama `GameStateSnapshotProcessor.build_snapshot()`;
- `load_game()` chama `GameStateSnapshotProcessor.hydrate_snapshot()` antes de aplicar o estado no runtime;
- ao carregar, o jogo emite `game_loaded`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/game_state_snapshot_processor.gd|game_state_snapshot_processor.gd]]

## Persistence

`Persistence` é responsável pela leitura e escrita JSON.

Funções esperadas:

- salvar dicionário em arquivo JSON;
- carregar dicionário de arquivo JSON;
- retornar erro quando o arquivo não existir ou estiver inválido;
- manter a lógica de persistência separada do `GameState`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]

## EventBus

Ao carregar partida, o jogo deve emitir evento para que UI, painéis, notificações e outros sistemas possam reagir.

Evento atual:

- `game_loaded`

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

---

# Regra oficial

O save/load deve restaurar uma partida jogável completa.

O sistema de persistência deve salvar estado, não recalcular arbitrariamente regras que já foram resolvidas.

Padrão correto:

```text
GameState monta snapshot
→ Persistence salva JSON
→ load_game carrega JSON
→ GameState restaura estado
→ EventBus emite game_loaded
→ UI e módulos reagem
```

O sistema de save/load não deve:

- decidir novas regras econômicas;
- recalcular leilões por conta própria;
- alterar caixa sem comando do ciclo econômico;
- modificar reputação sem evento/regra correspondente;
- mudar NPCs de forma implícita;
- sobrescrever estado sem validação.

---

# Snapshot esperado

Um snapshot de save deve conter, no mínimo:

```gdscript
{
	"save_version": "0.1",
	"day": day,
	"month": month,
	"year": year,
	"player": player,
	"npcs": npcs,
	"participants": participants,
	"map_lots": map_lots,
	"auctions": auctions,
	"gazeta_news": gazeta_news,
	"metadata": {
		"created_at": created_at,
		"project_version": project_version
	}
}
```

## Campos importantes

| Campo | Função |
|---|---|
| `save_version` | Permite migração futura de saves |
| `day` | Dia atual do jogo |
| `month` | Mês atual do jogo |
| `year` | Ano atual do jogo |
| `player` | Estado completo do jogador |
| `npcs` | Estado dos NPCs |
| `participants` | Participantes econômicos |
| `map_lots` | Lotes, donos, construções e estados visuais |
| `auctions` | Leilões ativos e encerrados relevantes |
| `gazeta_news` | Notícias publicadas |
| `metadata` | Informações técnicas do save |

---

# Dados que precisam permanecer consistentes

## Participantes

Ao carregar o save, participantes devem preservar:

- `id`;
- nome;
- caixa;
- patrimônio;
- renda mensal;
- ativos;
- dívidas;
- reputação;
- restrições;
- contas pendentes;
- transações relevantes.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Mapa e lotes

O mapa deve preservar:

- propriedade dos lotes;
- estado público/privado;
- construção atual;
- progresso de obra;
- valor;
- estado visual;
- receita;
- custos;
- relação com leilões.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]

## Leilões

Leilões devem preservar:

- `auction_id`;
- tipo;
- lote associado;
- vendedor;
- lances;
- maior lance;
- prazo restante;
- status;
- vencedor, quando houver.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]

## Bancos e crédito

Contratos financeiros devem preservar:

- `contract_id`;
- tipo;
- status;
- participante;
- valor original;
- saldo devedor;
- taxa;
- prazo;
- meses pagos;
- meses em atraso;
- histórico de pagamento;
- garantias;
- restrições.

Relacionado:

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Gazeta

A Gazeta deve preservar:

- notícias publicadas;
- data da notícia;
- categoria;
- importância;
- relação com eventos;
- histórico narrativo relevante.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]

---

# Versionamento de save

Status: **pendente**.

O versionamento será necessário quando o formato do save mudar entre versões do projeto.

## Regra futura

Todo save deve ter:

```gdscript
"save_version": "0.1"
```

Quando campos mudarem, o sistema deve ser capaz de:

- identificar versão antiga;
- preencher campos ausentes com valores padrão;
- migrar estruturas antigas para novas;
- preservar compatibilidade básica;
- informar erro quando um save for incompatível.

## Exemplos de migração futura

- adicionar carteira de investimentos;
- adicionar notificações persistidas;
- adicionar governança;
- adicionar concessões;
- adicionar casos legais;
- adicionar histórico de eventos;
- alterar estrutura de participantes;
- alterar estrutura de lotes.

---

# Persistência de eventos

Status: **pendente/parcial**.

O `EventBus` já possui histórico técnico simples, mas a persistência desse histórico ainda não é requisito fechado.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

## Regra futura

Persistir eventos apenas se houver utilidade clara para:

- replay;
- auditoria;
- debug;
- histórico narrativo;
- Gazeta;
- relatórios;
- análise de bugs.

Nem todo evento técnico precisa ser salvo permanentemente.

Eventos narrativos e críticos podem ter prioridade.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

---

# Módulos afetados por save/load

| Módulo | Dados que precisam persistir |
|---|---|
| [[docs/modulos/nucleo|Módulo 1 — Núcleo]] | Data, ciclos, estado global |
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Jogador, NPCs, caixa, patrimônio, reputação |
| [[docs/modulos/mapa|Módulo 3 — Mapa]] | Estrutura territorial e UPT |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Lotes, donos, construções e estados visuais |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Demanda regional e população, quando aplicável |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Ativos, receitas, maturidade e operação |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Contratos, dívidas, parcelas, inadimplência |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Leilões ativos, lances, prazos e vencedores |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Estado econômico, personalidade e progresso |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, multas, reputação institucional |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Profissionais contratados e efeitos |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias publicadas |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Notificações persistentes, se necessário |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Preferências de UI, se necessário |

---

# Pendências

- Persistir carteira de investimentos.
- Persistir notificações importantes.
- Persistir governança.
- Persistir concessões.
- Persistir casos legais.
- Persistir histórico de eventos quando virar requisito de depuração, replay ou auditoria.
- Criar versionamento de save.
- Criar migração de saves antigos.
- Validar schema mínimo do save.
- Criar mensagens de erro para save corrompido.
- Criar slots de save.
- Criar tela de carregar/salvar.
- Criar opção de apagar save.
- Criar backup antes de sobrescrever.
- Criar testes específicos de save/load para ciclos longos.
- Garantir que o carregamento restaure leilões, dívidas, contas e Gazeta sem perda.

---

# Critério de conclusão

O submódulo estará completo quando o save restaurar uma partida jogável completa, incluindo:

- calendário;
- jogador;
- NPCs;
- participantes;
- mapa;
- lotes;
- ativos;
- construções;
- investimentos;
- dívidas;
- contratos;
- contas pendentes;
- leilões;
- governança;
- notificações relevantes;
- Gazeta;
- eventos críticos;
- estado econômico completo.

Critérios técnicos mínimos:

- salvar partida;
- carregar partida;
- preservar data;
- preservar jogador;
- preservar NPCs;
- preservar mapa/lotes;
- preservar leilões;
- preservar dívidas;
- preservar Gazeta;
- emitir `game_loaded`;
- ter versionamento de save;
- ter testes automatizados de save/load.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| `Persistence` autoload | Implementado |
| `save_json()` | Implementado |
| `load_json()` | Implementado |
| `GameState.save_game()` | Implementado |
| `GameState.load_game()` | Implementado |
| Emissão de `game_loaded` | Implementado |
| Autosave mensal | Implementado |
| Persistência de data | Implementado |
| Persistência do jogador | Parcial funcional |
| Persistência de NPCs | Parcial funcional |
| Persistência de mapa/lotes | Parcial funcional |
| Persistência de leilões | Parcial funcional |
| Persistência da Gazeta | Parcial funcional |
| Persistência de dívidas | Parcial funcional |
| Persistência de carteira de investimentos | Pendente |
| Persistência de notificações | Pendente |
| Persistência de governança avançada | Pendente |
| Persistência de concessões | Pendente |
| Persistência de casos legais | Pendente |
| Versionamento de save | Pendente |
| Migração de saves antigos | Pendente |
| Slots de save | Pendente |
| UI de save/load | Pendente |

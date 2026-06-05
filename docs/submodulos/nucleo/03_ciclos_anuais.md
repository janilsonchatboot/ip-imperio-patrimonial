---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.3
submodulo_nome: Ciclos Anuais
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.3 — Ciclos Anuais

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
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Executar rotinas que devem ocorrer na virada de ano.

O ciclo anual deve consolidar sistemas de longo prazo, como:

- balanço anual;
- evolução patrimonial;
- reputação;
- auditorias;
- rankings;
- concessões;
- sazonalidade turística;
- valorização e depreciação;
- títulos;
- reportagens especiais;
- eventos institucionais;
- evolução urbana.

---

# Implementação atual

Status: **parcial funcional**.

A virada anual já é detectada por:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|Calendar.advance_day()]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState.advance_day()]]

Quando o mês avança de **12 para 1**, o jogo:

- incrementa o ano;
- detecta a virada anual;
- chama [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_cycle_processor.gd|AnnualCycleProcessor]];
- gera resumo estrutural anual do jogador;
- gera resumo/ranking anual de NPCs;
- inclui resumo de mapa, contas pendentes e eventos anuais;
- inclui auditoria anual estrutural via `AnnualAuditProcessor`;
- gera obrigações anuais de governança como `pending_bills` quando a auditoria encontra contas pendentes;
- revisa concessões ativas, reduzindo `remaining_months` em 12 meses e expirando contratos sem prazo restante;
- inclui sazonalidade anual via `TourismSeasonProcessor`;
- emite o evento `year_started` com payload público estruturado, sem expor participantes internos completos.

---

# Regra oficial

O ciclo anual deve processar sistemas de longo prazo.

Ele não deve substituir o ciclo mensal.

A lógica correta é:

```text
ciclo diário
→ acompanha eventos de curto prazo

ciclo mensal
→ fecha receitas, custos, contas, cobranças e obrigações recorrentes

ciclo anual
→ consolida evolução estrutural, reputação, rankings, concessões, auditorias e eventos especiais
```

O ciclo anual deve ser acionado pelo Núcleo, mas as regras específicas devem ficar nos módulos responsáveis.

---

# Fluxo esperado

Na virada de ano, o fluxo esperado é:

```text
Calendar.advance_day()
→ detecta mudança de ano
→ GameState.advance_day()
→ MonthlyCycleProcessor fecha o mês 12
→ AnnualCycleProcessor calcula resumo estrutural anual
→ EventBus.emit("year_started", annual_result)
→ UI/Gazeta/Notificações podem reagir ao payload anual
→ autosave mensal registra estado pós-fechamento
```

---

# Sistemas anuais esperados

## Balanço anual

O balanço anual deve consolidar:

- patrimônio inicial do ano;
- patrimônio final do ano;
- crescimento patrimonial;
- caixa inicial;
- caixa final;
- renda acumulada;
- custos acumulados;
- dívidas;
- inadimplência;
- impostos;
- multas;
- ativos adquiridos;
- ativos vendidos;
- obras concluídas;
- leilões vencidos.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

## Concessões

Concessões temporárias devem ser verificadas no ciclo anual ou em ciclos plurianuais.

Exemplos:

- concessões de 2 anos;
- concessões de 5 anos;
- renovação;
- vencimento;
- penalidades;
- disputa por nova concessão.

Relacionado:

- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

## Turismo e sazonalidade

O ciclo anual deve futuramente alimentar:

- alta temporada;
- baixa temporada;
- eventos turísticos;
- demanda reprimida;
- ocupação hoteleira;
- valorização de regiões turísticas;
- calendário de praias e atrativos.

Relacionado:

- [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação Regional e Localização]]

## Reputação e títulos

A virada anual pode consolidar reputação, títulos e reconhecimento público.

Exemplos:

- melhor empresário do ano;
- maior filantropo;
- maior devedor;
- maior crescimento patrimonial;
- destaque institucional;
- empresário mais confiável;
- empreendedor turístico do ano.

Relacionado:

- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia, Instituições Sociais e Títulos]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]

## Governança e auditorias

O ciclo anual deve futuramente processar:

- auditorias;
- irregularidades acumuladas;
- multas institucionais;
- restrições;
- avaliação de reputação institucional;
- risco legal;
- bloqueios de crédito ou concessões.

Relacionado:

- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]]
- [[docs/regras/regras_governanca|Regras de Governança]]

## Rankings

Rankings anuais devem permitir comparação entre jogador e NPCs.

Possíveis rankings:

- maior patrimônio;
- maior crescimento anual;
- maior renda mensal;
- maior número de ativos;
- maior reputação;
- maior influência institucional;
- maior atuação filantrópica;
- maior endividamento;
- maior número de leilões vencidos.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]

---

# Integrações atuais

## Calendar

A virada anual depende do calendário.

Relacionado:

- [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e Tempo do Jogo]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]

## GameState

`GameState.advance_day()` detecta a virada de ano, chama o processador anual e emite evento.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## EventBus

O evento anual principal é:

- `year_started`

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

## AnnualCycleProcessor

`AnnualCycleProcessor` calcula um resumo anual puro, sem acessar autoloads e sem alterar estado.

Ele consolida:

- resumo financeiro do jogador;
- ativos, dívidas, contas pendentes e transações do jogador;
- resumo agregado de NPCs;
- ranking patrimonial de NPCs;
- resumo do mapa recebido do `GameState`;
- contadores da virada anual, como obras, leilões e expansões concluídas no dia.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_cycle_processor.gd|annual_cycle_processor.gd]]

---

# Integrações futuras

| Módulo | Uso no ciclo anual |
|---|---|
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Balanço anual de jogador e NPCs |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Valorização, depreciação e manutenção anual |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Evolução urbana e crescimento anual |
| [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação e Localização]] | Reavaliação de vocação territorial |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Maturidade anual de negócios |
| [[docs/modulos/turismo|Módulo 9 — Turismo]] | Sazonalidade, eventos e turismo anual |
| [[docs/modulos/utilidades|Módulo 10 — Utilidades]] | Concessões e serviços essenciais |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Histórico anual de dívida e inadimplência |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Estatísticas de leilões e concessões |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Rankings e evolução dos competidores |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Auditorias, obrigações e reputação institucional |
| [[docs/modulos/penalidades|Módulo 16 — Penalidades]] | Penalidades acumuladas e restrições |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Avaliação anual de eficiência profissional |
| [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia e Títulos]] | Títulos sociais e reconhecimento público |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Consolidação de reputação anual |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Edição especial de fim de ano |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas e resumo anual |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Tela de relatório anual |

---

# Payload atual de `year_started`

O evento `year_started` agora carrega dados úteis para módulos, UI, testes e Gazeta.

Payload ativo:

```gdscript
{
	"date": date_text,
	"previous_year": previous_year,
	"year": year,
	"player": player_summary,
	"npcs": npc_summary,
	"map": map_summary,
	"pending_bills": pending_bills_total,
	"audit": audit_summary,
	"seasonality": seasonality_summary,
	"annual_obligations": annual_obligations,
	"concessions": concession_summary,
	"completed_constructions": completed_constructions_count,
	"finalized_auctions": finalized_auctions_count,
	"completed_region_unlocks": completed_region_unlocks_count,
	"annual_events": annual_events,
}
```

Payloads futuros podem acrescentar reputação anual avançada, renovação/cassação de concessões e balanço contábil detalhado.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_cycle_processor.gd|annual_cycle_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_audit_processor.gd|annual_audit_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/tourism_season_processor.gd|tourism_season_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]

---

# Pendências

- Expandir fechamento anual completo.
- Criar relatório anual visual do jogador.
- Criar relatório anual visual dos NPCs.
- Expandir rankings patrimoniais.
- Criar rankings de reputação.
- Criar rankings de leilões.
- Expandir auditorias anuais com defesas, acordos e processos.
- Fazer sazonalidade afetar receitas turísticas e demanda reprimida.
- Integrar renovação, cassação e relicitação de concessões vencidas.
- Integrar valorização e depreciação anual.
- Integrar títulos e filantropia.
- Integrar Gazeta com edição especial anual.
- Criar UI de relatório anual.
- Ampliar testes de virada anual com efeitos de concessão, auditoria, turismo e reputação.

---

# Critério de conclusão

O submódulo estará completo quando a virada de ano executar rotinas próprias além de apenas emitir evento.

Critérios mínimos:

- detectar virada de ano;
- emitir evento anual;
- consolidar balanço anual do jogador;
- consolidar balanço anual dos NPCs;
- gerar rankings;
- processar obrigações anuais;
- processar concessões vencendo;
- aplicar eventos institucionais;
- atualizar reputação anual;
- gerar notícia ou edição especial da Gazeta;
- persistir o estado após o fechamento anual;
- possuir testes automatizados de virada anual.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| Detecção de virada anual | Implementado |
| Incremento do ano | Implementado |
| Evento `year_started` | Implementado |
| `AnnualCycleProcessor` | Implementado |
| Fechamento anual financeiro | Parcial funcional |
| Relatório anual do jogador | Parcial funcional |
| Relatório anual dos NPCs | Parcial funcional |
| Rankings anuais | Parcial funcional |
| Auditorias anuais | Parcial funcional |
| Concessões plurianuais | Pendente |
| Sazonalidade turística anual | Parcial funcional |
| Títulos anuais | Pendente |
| Gazeta especial anual | Pendente |
| UI de relatório anual | Pendente |

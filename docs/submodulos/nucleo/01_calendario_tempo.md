---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.1
submodulo_nome: Calendário e Tempo do Jogo
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.1 — Calendário e Tempo do Jogo

## Módulo pai

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/submodulos/nucleo/_index|Submódulos — Módulo 1]]

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[PAINEL_IP|PAINEL_IP]]

## Submódulos relacionados

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Controlar a data interna do jogo e fornecer as regras básicas de avanço temporal.

Este submódulo define:

- dia atual;
- mês atual;
- ano atual;
- hora atual;
- minuto atual;
- virada de mês;
- virada de ano;
- formatação da data;
- velocidade automática do relógio;
- flags temporais usadas pelo Núcleo;
- base futura para sazonalidade e eventos especiais.

---

# Implementação atual

Status: **parcial funcional**.

Arquivo principal:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]

Orquestração atual:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState.advance_day()]]

---

# Regras ativas

- 1 mês tem **30 dias**.
- 1 ano tem **12 meses**.
- 1 dia de jogo equivale a **10 minutos de tempo real**.
- O relógio visível usa apenas **hora e minuto**.
- A escala automática é de **144 segundos de jogo por 1 segundo real**.
- O calendário retorna flags de virada de mês e virada de ano.
- A formatação atual usa o padrão:

```text
Ano X, Mês Y, Dia Z HH:MM
```

- `GameState.advance_day()` é a autoridade para fechar um dia de jogo completo.
- `GameState._process(delta)` alimenta o relógio automático e delega avanço para `GameState.advance_time_seconds()`.
- `GameState.advance_time_seconds()` fecha o ciclo diário ao cruzar meia-noite.
- Obras em andamento avançam um dia por chamada de `GameState.advance_day()`.
- Leilões ativos reduzem prazo diário e podem ser finalizados automaticamente quando vencem.
- Ciclos mensais dependem da flag de virada de mês.
- Ciclos anuais dependem da flag de virada de ano.

---

# Regra oficial

Nada importante deve avançar sozinho fora do Núcleo.

Devem ser acionados pelo calendário, pelos ciclos do Núcleo ou por eventos emitidos a partir dele:

- obras;
- leilões;
- renda;
- dívidas;
- impostos;
- multas;
- cobranças;
- concessões;
- sazonalidade;
- notícias;
- notificações;
- ações periódicas de NPCs.

O calendário não deve executar regras de negócio complexas.

Ele deve apenas informar avanço temporal e permitir que o [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]] e os processadores especializados reajam.

---

# Integrações ativas

## GameState

`GameState.advance_day()` chama `Calendar.advance_day()` e usa as flags retornadas para decidir o que processar.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## Ciclos mensais

A virada de mês aciona processamento mensal.

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

## Ciclos anuais

A virada de ano já pode ser detectada, mas o ciclo anual ainda é parcial.

Relacionado:

- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]]

## Obras

Obras em andamento avançam conforme o tempo diário.

Relacionado:

- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]

## Leilões

Leilões ativos reduzem prazo diariamente e podem ser encerrados quando vencem.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]

## Eventos

O avanço temporal deve emitir ou acionar eventos relevantes.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]

## Save/load

O calendário precisa ser persistido junto ao estado global do jogo.

Relacionado:

- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]

---

# Módulos afetados pelo calendário

| Módulo | Dependência temporal |
|---|---|
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Obras, construção, reforma, manutenção |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Crescimento, ocupação, demanda regional |
| [[docs/modulos/turismo|Módulo 9 — Turismo]] | Sazonalidade, alta/baixa temporada |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Parcelas, cobrança mensal, inadimplência |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Prazos e encerramento |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Ações periódicas e ciclos econômicos |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Impostos, multas, obrigações |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Salários, bônus, efeitos mensais |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Publicações e eventos datados |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas por vencimento e eventos |
| [[docs/modulos/interface|Módulo 22 — Interface]] | HUD de data, relógio e ciclo |

---

# Fluxo esperado

## Relógio automático

O avanço automático deve seguir a lógica geral:

```text
Delta real do frame
→ GameState._process(delta)
→ converte pela escala 10 minutos reais = 1 dia de jogo
→ GameState.advance_time_seconds()
→ se cruzar meia-noite, completa o ciclo diário
→ processadores diários
→ eventos são emitidos
→ UI/notificações são atualizadas
```

O relógio pode manter segundos internamente para cálculo e compatibilidade com prazos, mas a interface principal deve mostrar apenas hora e minuto.

## Avanço diário

O avanço diário deve seguir a lógica geral:

```text
Jogador/tempo automático solicita avanço
→ GameState.advance_day()
→ Calendar.advance_day()
→ flags de virada são retornadas
→ Núcleo processa efeitos diários
→ se virou mês, processa ciclo mensal
→ se virou ano, processa ciclo anual
→ eventos são emitidos
→ UI/notificações são atualizadas
```

## Virada de mês

Na virada de mês, o calendário apenas informa que houve mudança mensal.

O processamento pertence aos módulos responsáveis:

- economia;
- cobranças;
- obrigações;
- NPCs;
- governança;
- notificações;
- Gazeta.

## Virada de ano

Na virada de ano, o calendário apenas informa que houve mudança anual.

O processamento anual completo ainda é pendente/parcial e deve futuramente acionar:

- sazonalidade;
- concessões;
- auditorias;
- rankings;
- títulos;
- valorização/depreciação;
- reportagens especiais.

---

# Eventos temporais esperados

Eventos já existentes ou esperados a partir do calendário e do Núcleo:

- `day_started`;
- `time_advanced`;
- `day_ended`;
- `day_advanced`;
- `month_processed`;
- `year_started`;
- `game_started`;
- `game_loaded`.

Eventos de módulos acionados por ciclo temporal:

- `auction_deadlines_processed`;
- `auction_finalized`;
- `pending_bills_generated`;
- `bills_paid`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_defaulted`;
- `monthly_collection_processed`;
- `gazeta_news_published`.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

---

# Pendências

- Criar calendário sazonal.
- Definir estações ou períodos econômicos.
- Definir alta e baixa temporada turística.
- Definir datas especiais.
- Integrar sazonalidade com:
  - turismo;
  - demanda regional;
  - eventos globais;
  - Gazeta;
  - notificações.
- Criar controles avançados de tempo:
  - pausa;
  - aceleração;
  - velocidade configurável.
- Criar controles avançados de tempo além do avanço manual já exposto na `TopBar`.
- Testar viradas longas de mês e ano em simulações maiores.
- Garantir persistência limpa de data em save/load.
- Definir se eventos temporais devem carregar data normalizada no payload.

---

# Critério de conclusão

O submódulo estará completo quando suportar:

- avanço diário;
- avanço mensal;
- avanço anual;
- calendário sazonal;
- datas especiais;
- eventos temporais rastreáveis;
- integração com módulos dependentes de tempo;
- persistência correta da data;
- testes automatizados para virada de dia, mês, ano e sazonalidade.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| Avanço diário | Parcial funcional |
| Mês de 30 dias | Implementado |
| Ano de 12 meses | Implementado |
| Flag de virada de mês | Implementado |
| Flag de virada de ano | Implementado |
| Formatação de data e hora | Implementado |
| Integração com GameState | Implementado |
| Obras avançando por dia | Implementado |
| Leilões reduzindo prazo diário | Implementado |
| Eventos diários | Parcial funcional |
| Persistência da data | Parcial funcional |
| Velocidade automática do tempo | Parcial funcional |
| Calendário sazonal | Pendente |
| Alta/baixa temporada | Pendente |
| Datas especiais | Pendente |
| UI avançada de calendário | Pendente |

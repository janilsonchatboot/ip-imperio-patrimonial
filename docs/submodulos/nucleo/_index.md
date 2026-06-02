---
tipo: indice_submodulos
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
modulo_nome: Núcleo do Jogo
documento_normativo: true
---

# Submódulos — Módulo 1 — Núcleo do Jogo

## Módulo pai

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/regras/regras_nucleo|Regras do Núcleo]]

---

## Índice oficial

| # | Submódulo | Documento | Status | Implementação atual |
|---:|---|---|---|---|
| 1.1 | Calendário e tempo do jogo | [[docs/submodulos/nucleo/01_calendario_tempo|01_calendario_tempo]] | Parcial funcional | `Calendar.advance_day()` e `GameState.advance_day()` |
| 1.2 | Ciclos mensais | [[docs/submodulos/nucleo/02_ciclos_mensais|02_ciclos_mensais]] | Parcial funcional | `MonthlyCycleProcessor` fecha renda/contas do jogador e NPCs; `GameState` coordena bancos, governança, NPCs e autosave |
| 1.3 | Ciclos anuais | [[docs/submodulos/nucleo/03_ciclos_anuais|03_ciclos_anuais]] | Parcial funcional | `AnnualCycleProcessor` consolida resumo anual, ranking de NPCs e payload `year_started` |
| 1.4 | Eventos globais | [[docs/submodulos/nucleo/04_eventos_globais|04_eventos_globais]] | Parcial funcional | `EventCatalog` e `EventBus` centralizam eventos |
| 1.5 | Processador econômico | [[docs/submodulos/nucleo/05_processador_economico|05_processador_economico]] | Parcial funcional | `EconomyProcessor` processa fluxo mensal e obrigações |
| 1.6 | Barramento de eventos | [[docs/submodulos/nucleo/06_barramento_eventos|06_barramento_eventos]] | Parcial funcional | `EventBus.subscribe()`, `unsubscribe()` e `emit()` |
| 1.7 | Salvamento e carregamento | [[docs/submodulos/nucleo/07_salvamento_carregamento|07_salvamento_carregamento]] | Parcial funcional | `Persistence` salva/carrega JSON e `GameState` restaura estado |

---

## Regra arquitetural

```text
GameState é orquestrador, não depósito de lógica.
```

O Núcleo controla calendário, ciclos, eventos e persistência, mas deve delegar regras específicas para processadores e módulos especializados.

## UI relacionada

- A data completa do jogo deve ser exibida no HUD no formato `Ano X, Mês Y, Dia Z`.
- O avanço manual de dia fica exposto na `TopBar` pelo comando `Avancar Dia`.
- A interface deve atualizar data e resumo pelo estado pós-processamento do dia, usando eventos como `day_ended` e `day_advanced`.
- Fechamentos mensal e anual continuam pendentes como telas próprias.

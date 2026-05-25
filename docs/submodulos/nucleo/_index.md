# Submódulos — Módulo 1 — Núcleo do Jogo

Este índice organiza a documentação do Módulo 1 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar tempo, ciclos econômicos, processamento periódico, eventos globais, comunicação entre módulos e salvamento/carregamento.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Calendário e tempo do jogo | `01_calendario_tempo.md` |
| 2 | Ciclos mensais | `02_ciclos_mensais.md` |
| 3 | Ciclos anuais | `03_ciclos_anuais.md` |
| 4 | Eventos globais | `04_eventos_globais.md` |
| 5 | Processador de renda, custos, impostos e obrigações | `05_processador_economico.md` |
| 6 | Barramento de eventos entre módulos | `06_barramento_eventos.md` |
| 7 | Sistema de salvamento/carregamento | `07_salvamento_carregamento.md` |

## Regra consolidada

O Núcleo coordena tempo, ciclos e comunicação, mas não deve concentrar a regra detalhada dos demais módulos. Sempre que possível, sistemas devem se comunicar por `EventBus` ou interfaces bem definidas.

## Implementação atual

- `calendar.gd` controla dias, meses e anos.
- `GameState.advance_day()` orquestra virada de dia, mês e ano.
- `economy_processor.gd` processa fluxo mensal líquido básico.
- `event_bus.gd` comunica módulos, evita inscrição duplicada e guarda histórico simples.
- `persistence.gd` salva/carrega JSON.
- `GameState.save_game()` e `load_game()` salvam participantes, mapa/lotes, leilões e Gazeta.

## Pendências macro

- Expandir ciclo mensal para custos detalhados, impostos, dívidas, multas, manutenção e obrigações.
- Criar ciclo diário de obras, vencimentos, notificações e encerramento de leilões.
- Criar ciclo anual/sazonal para turismo, concessões, rankings e auditorias.
- Definir lista final de eventos oficiais do MVP.
- Reduzir gradualmente a concentração de regras em `GameState`.

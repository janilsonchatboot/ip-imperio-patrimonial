# Submódulo 1.6 — Barramento de Eventos entre Módulos

## Responsabilidade

Permitir comunicação entre módulos sem acoplamento direto.

## Implementação atual

Arquivo principal:

- `02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd`

Funções ativas:

- `subscribe(event_name, listener)`
- `unsubscribe(event_name, listener)`
- `emit(event_name, data)`
- `get_event_history()`
- `clear_event_history()`

Autoload registrado:

- `EventBus`

Regras ativas:

- evita inscrição duplicada do mesmo listener;
- registra histórico técnico simples dos eventos emitidos.

## Integrações

- `GameState` usa o barramento para eventos globais.
- `Gazeta` já escuta eventos para gerar notícias automáticas.
- Módulos futuros devem ouvir eventos sem depender diretamente do emissor.

## Pendências

- Definir nomes oficiais de eventos.
- Criar testes para múltiplos listeners e cancelamento de inscrição.
- Definir política de retenção do histórico de eventos.

## Critério de conclusão

O submódulo estará completo quando suportar comunicação modular confiável, testada e com eventos padronizados.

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

Autoload registrado:

- `EventBus`

## Integrações

- `GameState` usa o barramento para eventos globais.
- Módulos futuros devem ouvir eventos sem depender diretamente do emissor.

## Pendências

- Evitar inscrição duplicada do mesmo listener.
- Registrar histórico opcional de eventos.
- Definir nomes oficiais de eventos.
- Criar testes para múltiplos listeners e cancelamento de inscrição.

## Critério de conclusão

O submódulo estará completo quando suportar comunicação modular confiável, testada e com eventos padronizados.

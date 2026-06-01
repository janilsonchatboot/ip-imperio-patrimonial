# Submódulo 17.6 — Consultores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Oportunidades, avaliação e inteligência de mercado.

## Estado atual

- **MVP implementado.** Catálogo com **Consultor de Leilões** (R$ 4.000/mês, bônus operacional +1) disponível a partir do nível Bronze (2).
- Contratação e demissão funcionais via `GameState`. Eventos emitidos no `EventBus`.
- NPCs com personalidade `agressivo_leiloes`, `empresarial`, `especulador` ou `gestor_organizado` contratam consultor automaticamente.
- Bônus operacional (+1 leilão de compra) integrado aos limites operacionais do participante.

## Integrações esperadas

- ✅ Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- ✅ Participantes para caixa, limites e estado legal.
- ✅ NPCs contratam automaticamente (Módulo 14).
- ✅ Bônus operacional integrado a `Participant.get_operational_limits()`.
- Pendente: Notificações e Gazeta.
- Pendente: Dicas de mercado geradas por consultor.
- Pendente: UI de contratação/demissão.

## Pendências

- Dicas de leilão/mercado geradas pelo consultor.
- UI e notificações.

## Critério de conclusão

Parcial. Catálogo, contratação, bônus e NPCs implementados. Falta UI, notificações e dicas.

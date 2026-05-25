# Submódulo 21.6 — Integração com penalidades

Módulo pai: 21 — Notificações, Eventos e Alertas
Referência: Documento mestre seção 24.

## Objetivo

Avisos que podem virar multa, processo ou restrição.

## Estado atual

- Não implementado como sistema de UI.
- EventBus já existe e pode servir de base para roteamento de eventos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade Notification persistida.
- Criar caixa de entrada/alertas na UI.
- Integrar vencimentos, oportunidades, riscos, governança e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

# Submódulo 13.4 — Leilão de concessões

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Disputa por serviços essenciais e ativos regulados.

## Estado atual

- Não implementado como sistema ativo.
- Limites operacionais de leilão já existem no módulo de participantes, mas ainda não bloqueiam ações reais de leilão.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade Auction persistida.
- Criar lances, prazos, vencedor e liquidação.
- Integrar NPCs, reputação, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

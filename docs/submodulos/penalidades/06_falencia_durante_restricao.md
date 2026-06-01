# Submódulo 16.6 — Falência durante restrição

Módulo pai: 16 — Penalidades, Prisão e Gestão Assistida
Referência: Documento mestre seção 19.

## Objetivo

Risco de quebra por falta de gestão.

## Estado atual

- Planejado.
- O código atual possui estados legais e bloqueios operacionais, mas ainda não há regra de falência causada por restrição/prisão.
- Falência durante restrição deve depender de caixa, dívidas, profissionais, inadimplência e tempo sob bloqueio.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar risco progressivo de falência durante bloqueio/prisão.
- Integrar risco com profissionais, contas, banco, ativos e leilão forçado.
- Criar alerta e painel de recuperação antes do colapso.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

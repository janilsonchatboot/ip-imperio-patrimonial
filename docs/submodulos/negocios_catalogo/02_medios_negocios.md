# Submódulo 8.2 — Médios negócios

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Empresas intermediárias com maior custo e gestão.

## Estado atual

- Parcial.
- `property_types.csv` já marca negócios médios com `business_size = medio`.
- Mercado de Bairro e Pousada Simples já exigem contador em dado de catálogo (`requires_accountant = true`).
- A exigência ainda é informativa; o bloqueio real será integrado ao módulo de profissionais.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Bloquear/penalizar operação sem contador quando o módulo de profissionais entrar.
- Calibrar demanda mínima e risco por porte.
- Integrar falência operacional com leilões, reputação e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

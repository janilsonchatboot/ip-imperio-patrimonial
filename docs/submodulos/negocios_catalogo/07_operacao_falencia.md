# Submódulo 8.7 — Operação e falência

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Custos, obrigações, risco de prejuízo e encerramento.

## Estado atual

- Parcial.
- property_types.csv funciona como catálogo inicial de construções.
- Negócios com maturação configurada já ajustam receita por maturidade e demanda regional.
- Comércio com `operation_regime` `day_business` ou `essential_business` já recebe caixa diariamente, em 1/30 da receita mensal recalculada. O ciclo mensal mantém a competência para impostos, custos e relatórios, mas não paga de novo a receita diária.
- Comércios, hotéis, pousadas e negócios até nível 3 já têm custo operacional agregado: utilidades + IPTU equivalem a 70% da base líquida de 1%, sem aluguel residencial.
- Ainda não há falência operacional, exigência ativa de profissionais ou operação complexa por estoque/turno.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expandir catálogo em categorias oficiais.
- Expandir operação por negócio para custos variáveis, profissionais, estoque simplificado, turnos e regimes além do comércio diário MVP.
- Integrar falência operacional com leilões, reputação e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

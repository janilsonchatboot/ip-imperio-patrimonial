# Submódulo 8.2 — Médios negócios

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Empresas intermediárias com maior custo e gestão.

## Estado atual

- Parcial.
- `property_types.csv` já marca negócios médios com `business_size = medio`.
- Mercado de Bairro e Pousada Simples já exigem contador em dado de catálogo (`requires_accountant = true`).
- A exigência de contador já é ativa: ausência gera multa de governança e aumenta risco operacional mensal; cobertura reduz risco e acelera maturação.
- Falha operacional degrada o ativo/lote, zera receita bruta do mês, preserva custos como prejuízo e publica notícia na Gazeta.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar demanda mínima e risco por porte.
- Definir recuperação, bloqueio ou leilão forçado quando a falha operacional persistir.
- Integrar falência operacional com reputação, crédito e concorrência.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

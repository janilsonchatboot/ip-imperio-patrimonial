# Submódulo 8.1 — Pequenos negócios

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Ativos de baixo custo e operação simples.

## Estado atual

- Parcial.
- `property_types.csv` já marca pequenos negócios com `business_size = pequeno`.
- Pequenos negócios de nível 1 não exigem contador no MVP.
- Loja Pequena e Sala Comercial já usam demanda regional e maturação simples.
- Pequenos negócios entram no check mensal de risco operacional; demanda baixa, maturidade inicial e estado visual ruim podem colocar o ativo em atenção/crítico/falha.
- A aba Empreendimentos já exibe maturidade, demanda, risco e status operacional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Ampliar catálogo com mercearia, oficina simples e restaurante simples.
- Calibrar risco por tipo de pequeno negócio.
- Integrar falha operacional com recuperação, leilão forçado e reputação.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

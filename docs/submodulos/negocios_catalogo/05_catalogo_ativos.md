# Submódulo 8.5 — Catálogo de ativos

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Tabela oficial de custo, UPT, renda, risco e requisitos.

## Estado atual

- Parcial.
- `property_types.csv` funciona como catálogo inicial de construções e negócios.
- `PropertyCatalogProcessor` é o processador responsável por carregar o CSV e derivar custo, valor, renda, IPTU, custo mensal, UPT e campos visuais. O contrato público segue via `GameState.get_building_data()`.
- O catálogo já possui categoria, porte, nível, UPT, custo, valor, renda base, custo mensal, exigência de contador, maturidade inicial, prazo de maturação e risco base.
- O schema consolidado também registra `construction_days`, `fast_track_cost_multiplier`, `fast_track_day_factor`, `max_construction_crews`, `min_lot_type`, `allow_lot_annexation`, `allowed_categories`, `ideal_vocation`, `recommended_class`, `residential_capacity`, `tourism_capacity`, `commercial_capacity`, `jobs_generated`, `utility_consumption`, `required_professional`, `operation_regime`, `failure_mode`, `can_be_stock_asset` e `strategic_asset_type`.
- O catálogo alimenta o `cost_model`: residenciais usam `residential_pass_through`; comércios, hotéis, pousadas e negócios até nível 3 usam `business_utilities_tax_fixed`, com utilidades + IPTU fixados em 70% da base líquida de 1%.
- `construction_days` define o prazo normal da obra. `fast_track_cost_multiplier`, `fast_track_day_factor` e `max_construction_crews` já são regra ativa para aceleração paga de obras do jogador e dos NPCs.
- Ainda não há catálogo completo de serviços, logística, negócios estratégicos e utilidades.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expandir catálogo em categorias oficiais usando o schema consolidado.
- Separar residenciais, comerciais, serviços, turismo, logística e estratégicos.
- Fazer o código usar `required_professional`, `operation_regime`, capacidades, empregos e consumo de utilidades como regra ativa.
- Integrar falência operacional com leilões, reputação e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

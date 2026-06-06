# Submódulo 6.4 — Demanda comercial

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Procura por lojas, mercados, serviços e comércio local.

## Estado atual

- Parcialmente implementado e já tem efeito econômico.
- `commercial_demand_index` é calculado por bairro a partir de demanda base, população local e UPT turística ativa.
- `PopulationSystem.get_building_sector()` separa comércio local, serviços profissionais, turismo e logística.
- `service_sector_demand.local_commerce` ajusta a leitura de lojas e mercados.
- `AssetRevenueProcessor` usa a demanda do setor do ativo para recalcular a receita de negócios comerciais.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar demanda por porte, concorrência local e saturação de negócios repetidos.
- Fazer concorrência e saturação reduzirem retorno de negócios repetidos.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

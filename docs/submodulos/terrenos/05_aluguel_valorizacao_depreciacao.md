# Submódulo 4.5 — Aluguel, valorização e depreciação

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Receita recorrente, valorização regional e perda por abandono.

## Regras oficiais

- Aluguel e renda devem depender de tipo, nível, localização, ocupação, demanda, turismo, gestão e custos.
- Residenciais usam a regra de aluguel-caixa vigente do tipo de imóvel; o bruto residencial soma aluguel e utilidades, enquanto IPTU permanece como custo fiscal separado.
- Utilidades residenciais variam pelo consumo equivalente de moradores contra a média do imóvel, sem alterar a fórmula de aluguel.
- Comércios, hotéis, pousadas e negócios até nível 3 não usam aluguel residencial: utilidades são custo fixo mensal de 70% da base líquida de 1%, ajustado por demanda/sazonalidade quando aplicável; IPTU permanece separado.
- Habitação atrai população; população sustenta comércio e serviços.
- Valorização aumenta com infraestrutura, fluxo, demanda, reputação regional e vocação adequada.
- Depreciação considera queda populacional, má gestão, degradação, vacância, abandono, queda regional e custo de recuperação.
- Imóvel mal localizado ou mal cuidado não deve ser máquina de dinheiro permanente.

## Estado atual

- Parcial.
- O protótipo já permite compra de lote, construção de Casa Simples e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.
- `GameState` e `AssetRevenueProcessor` recalculam `monthly_income`, `monthly_cost`, `monthly_property_tax`, `pass_through_cap_rate` e `cost_model` para manter residencial e negócio com modelos diferentes.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar valorização/depreciação por ciclo.
- Integrar população, demanda, turismo, manutenção, utilidades e reputação regional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

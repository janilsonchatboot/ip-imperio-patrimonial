# Submódulo 4.4 — Precificação e avaliação patrimonial

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Valor do terreno, construção, renda, risco, classe e demanda.

## Regras oficiais

- Ativos que geram lucro usam como referência: valor de venda = lucro anual líquido x 5.
- Todos os imóveis usam aluguel-caixa base mensal próximo de 1% do custo de construção ou aquisição do ativo.
- O aluguel bruto cobrado do inquilino residencial soma aluguel-caixa, utilidades e IPTU. Após pagar as contas pendentes, o ganho efetivo do proprietário é o aluguel-caixa.
- Utilidades + IPTU do ativo ficam limitados a 55% do aluguel-caixa líquido em residenciais.
- Em comércios, hotéis, pousadas e negócios até nível 3, não há aluguel residencial: utilidades + IPTU formam custo fixo mensal equivalente a 70% da base líquida de 1%, com ajustes de demanda/sazonalidade quando existirem.
- Hotéis, pousadas e imóveis sensíveis a turismo partem da mesma base, mas a renda efetiva é ajustada por ocupação, sazonalidade, demanda e gestão.
- Hotéis, condomínios e prédios com várias unidades usam cálculo próprio com unidades, ocupação, diária/aluguel, custos, vacância, sazonalidade, localização e gestão.
- NPCs podem pedir 10% a 20% acima do valor justo; ativos estratégicos podem ter sobrepreço maior.
- Classe de localização, vocação regional, população, turismo, infraestrutura, concorrência e risco de degradação afetam avaliação.
- Consultores podem indicar ativo caro, barato, subvalorizado ou arriscado.

## Estado atual

- Parcial.
- O protótipo já permite compra de lote, construção de Casa Simples e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Implementar fórmula de valor justo por lucro, localização e risco.
- Criar preço pedido e sobrepreço de NPCs.
- Integrar consultores e avisos de avaliação.
- Integrar preço com leilão, negociação privada e depreciação.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

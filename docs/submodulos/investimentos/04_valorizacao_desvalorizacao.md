# Submódulo 12.4 — Valorização/desvalorização

Módulo pai: 12 — Investimentos, Papéis e Dividendos
Referência: Documento mestre seção 15.

## Objetivo

Preço variável conforme desempenho e eventos.

## Estado atual

- Parcial.
- stocks.csv existe e GameState carrega ações com dividendo médio mensal.
- Ainda não há carteira real, compra/venda, UI, preço variável ou vínculo com desempenho das empresas.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar carteira de papéis por participante.
- Criar mercado de compra/venda e dividendos mensais.
- Conectar papéis ao desempenho real de empresas e controle societário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

# Submódulo 12.3 — Dividendos

Módulo pai: 12 — Investimentos, Papéis e Dividendos
Referência: Documento mestre seção 15.

## Objetivo

Distribuição de lucro e renda passiva.

## Estado atual

- Parcial funcional.
- `InvestmentProcessor.calculate_monthly_dividend()` calcula o dividendo médio mensal a partir de valor investido e yield anual.
- Ao comprar ações, o ativo `stock` registra `market_value`, `monthly_revenue`, `monthly_income` e `monthly_dividend`.
- `Participant.refresh_financials()` passa a considerar esses ativos no agregado de receita/renda mensal do participante.
- A aba `Carteira` e o popup **Bolsa Imperial** exibem dividendos atuais da posição e dividendos simulados para a ordem escolhida.
- O resumo superior da **Bolsa Imperial** lista todos os papéis possuídos pelo jogador em tabela rolável, com dividendo mensal individual por empresa e soma mensal da carteira.
- O crédito mensal ainda é MVP indireto via renda mensal do ativo; não há calendário específico de proventos, data-com, data-ex, retenção ou variação por lucro real.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Implementar calendário real de distribuição de dividendos por empresa.
- Registrar lançamentos mensais de proventos com fonte, ticker, quantidade e valor.
- Conectar dividendos ao lucro real das empresas listadas e ao controle societário.
- Exibir histórico de dividendos no popup da Bolsa Imperial e no extrato financeiro.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

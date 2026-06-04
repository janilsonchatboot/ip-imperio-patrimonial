# Submódulo 12.2 — Ações e papéis

Módulo pai: 12 — Investimentos, Papéis e Dividendos
Referência: Documento mestre seção 15.

## Objetivo

Tipos de participação e instrumentos.

## Estado atual

- Parcial funcional.
- `stocks.csv` existe e `GameState` carrega o catálogo de ações por ticker.
- `InvestmentProcessor` executa compra e venda de ações, consolida posição existente, calcula valor de mercado e registra transações.
- `GameState` expõe apenas fachadas finas para consulta, compra e venda do jogador.
- A aba `Carteira` mostra papéis possuídos, valor em carteira, dividendos mensais e catálogo disponível.
- O botão **Bolsa Imperial** abre popup central com análise do papel, posição atual, simulação de ordem, compra e venda.
- A ordem da Bolsa Imperial aceita quantidade livre de 0 a 1000 papéis por empresa/ticker. Quantidade 0 é neutra na UI; compra/venda executável começa em 1 papel e depende de caixa, posição atual, estado legal e limite de 1000 papéis por empresa.
- Limites operacionais de investimento usam `Participant.can_start_operation()`; participante bloqueado/restrito pode ser impedido conforme as regras de penalidade. O limite de quantidade é por empresa/ticker, não pela soma total da carteira.
- Preço ainda é fixo pelo catálogo; não há livro de ofertas, spread, preço dinâmico ou profundidade de mercado.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Incluir NPCs como compradores/vendedores de ações conforme perfil, caixa, reputação, nível e estratégia.
- Criar preço dinâmico por volatilidade, notícias, ciclo econômico e desempenho de empresas.
- Separar ordens simples de compra/venda de futuras ordens avançadas.
- Conectar papéis ao desempenho real de empresas, concessões e controle societário.
- Evoluir popup da Bolsa Imperial com filtros, histórico e gráficos.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

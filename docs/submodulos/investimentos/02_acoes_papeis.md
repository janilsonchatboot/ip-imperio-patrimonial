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
- A Bolsa Imperial lista 12 papéis iniciais, incluindo concessionárias e empresas imperiais de energia, água/saneamento, telecom, gás e coleta.
- Os preços e yields iniciais foram recalibrados por referência setorial brasileira: utilidades reguladas e seguradora entram como defensivas pagadoras, telecom fica madura e recorrente, petróleo/mineração seguem cíclicos, coleta/logística/turismo começam com dividendos menores por reinvestimento ou sazonalidade.
- A aba `Carteira` mostra papéis possuídos, valor em carteira, dividendos mensais e catálogo disponível.
- O botão **Bolsa Imperial** abre popup central com resumo superior em tabela rolável de todos os papéis possuídos, valor e dividendo mensal individual por empresa, soma de valor/dividendos, análise do papel, preço médio comprado quando há posição, posição atual, simulação de ordem, compra e venda.
- A ordem da Bolsa Imperial aceita quantidade livre de 0 a 1000 papéis por empresa/ticker. Quantidade 0 é neutra na UI; compra/venda executável começa em 1 papel e depende de caixa, posição atual, estado legal e limite de 1000 papéis por empresa.
- Limites operacionais de investimento usam `Participant.can_start_operation()`; participante bloqueado/restrito pode ser impedido conforme as regras de penalidade. O limite de quantidade é por empresa/ticker, não pela soma total da carteira.
- Papéis de infraestrutura e serviços têm preço/yield dinâmicos por retrato urbano; a valorização acompanha prédios, população, comércio, empregos e uso real dos serviços, enquanto o multiplicador de dividendos foi limitado para preservar progressão econômica. Ainda não há livro de ofertas, spread, profundidade de mercado, histórico gráfico ou volatilidade diária aplicada.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Incluir NPCs como compradores/vendedores de ações conforme perfil, caixa, reputação, nível e estratégia.
- Ampliar preço dinâmico com volatilidade, notícias, ciclo econômico e desempenho de empresas.
- Separar ordens simples de compra/venda de futuras ordens avançadas.
- Conectar papéis ao desempenho real de empresas, concessões e controle societário.
- Evoluir popup da Bolsa Imperial com filtros, histórico e gráficos.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

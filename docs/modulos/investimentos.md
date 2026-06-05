# Módulo 12 — Investimentos, Papéis e Dividendos

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 15.

## Responsabilidade

Controlar Banco Imperial, ações, papéis, dividendos, valorização, empresas listadas, controle societário e risco.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Banco Imperial | `01_banco_imperial.md` |
| 2 | Ações e papéis | `02_acoes_papeis.md` |
| 3 | Dividendos | `03_dividendos.md` |
| 4 | Valorização/desvalorização | `04_valorizacao_desvalorizacao.md` |
| 5 | Empresas listadas | `05_empresas_listadas.md` |
| 6 | Controle societário | `06_controle_societario.md` |
| 7 | Risco e manipulação | `07_risco_manipulacao.md` |

## Implementação atual

- Parcial funcional.
- `stocks.csv` existe e `GameState` carrega o catálogo de 12 ações iniciais.
- A base de preços e yields dos papéis foi recalibrada por referência setorial brasileira: bancos/seguradoras, energia, saneamento, telecom, petróleo, mineração, consumo urbano, turismo e logística partem de faixas mais plausíveis antes do multiplicador urbano.
- `InvestmentProcessor` concentra a lógica de compra, venda, posição, valor de mercado e dividendos mensais, mantendo `GameState` como fachada fina.
- A aba `Carteira` exibe papéis possuídos, valor em carteira, dividendos mensais e catálogo disponível.
- A aba `Carteira` possui botão **Bolsa Imperial**, que abre popup central com resumo superior em tabela rolável de todos os papéis possuídos, valor e dividendo mensal individual por empresa, soma de valor/dividendos, análise do papel, preço médio comprado quando há posição, posição atual, simulação de ordem, compra e venda.
- Compra/venda de ações do jogador já debita/credita caixa, atualiza ou remove a posição, registra transação e emite eventos `stock_purchased`/`stock_sold`.
- A ordem da Bolsa Imperial aceita quantidade livre de 0 a 1000 papéis por empresa/ticker. Quantidade 0 é neutra na UI; compra/venda executável começa em 1 papel e respeita caixa, posição atual, estado legal e limite de 1000 por empresa. A regra é compartilhada pelo `InvestmentProcessor`, portanto vale para jogador e NPCs quando estes operarem ações.
- Os dividendos mensais ficam registrados no ativo de tipo `stock` como `monthly_revenue`, `monthly_income` e `monthly_dividend`, entrando no cálculo financeiro do participante.
- Papéis de infraestrutura e serviços urbanos agora usam preço e yield dinâmicos: Energia, Água/Saneamento, Telecom, Gás, Coleta, Shoppings/Consumo, Turismo, Logística, Bancos e Seguros respondem a prédios ativos, população, demanda comercial, empregos, renda dos ativos e carga separada por energia, água, saneamento, telecom, gás e coleta.
- A progressão dinâmica foi suavizada: preço continua valorizando com cidade, população e negócios, mas o yield cresce em faixa mais controlada para evitar dividendos irreais no começo/meio do jogo.
- Ativos de concessão também são recalculados pelo retrato urbano por serviço: receita, custo, lucro mensal, valor de mercado e lance mínimo sobem ou caem conforme a cidade usa energia, água/saneamento, telecom, gás e coleta. O cálculo já expõe carga de serviço, estimativa tarifária, margem operacional, risco de falha e pressão de fiscalização.

## Pendências principais

- Expandir o mercado para NPCs, incluindo compra/venda por perfil, caixa, limite operacional e análise de oportunidade.
- Ampliar a regra dinâmica para empresas nível 5 listadas e controle societário.
- Criar volatilidade aplicada, risco de mercado, histórico de preço e eventos de manipulação.
- Criar filtros, histórico e gráficos do popup da Bolsa Imperial.
- Criar rede territorial real por concessionária, falhas/cassação e contrato de renovação.
- Integrar papéis avançados a empresas listadas e controle societário.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

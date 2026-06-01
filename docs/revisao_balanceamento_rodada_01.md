# Revisão de Balanceamento — Rodada 01

Data: 2026-05-25

Nota de vigência: esta rodada continua válida como base econômica inicial do MVP. A parte territorial/UPT foi parcialmente substituída pela [[revisao_balanceamento_rodada_02|Revisão de Balanceamento — Rodada 02]], que definiu 11.000 UPT totais e expansão bairro por bairro. A densidade de lotes vigente foi depois ampliada pela UPT v0.3 registrada nos guias oficiais do Módulo 3.

Nota de revisão 2026-05-31: a taxa de aluguel residencial foi atualizada de `0,5%` para `1%` ao mês sobre o custo de construção ou aquisição. O `1%` representa o caixa efetivo do imóvel; o aluguel bruto cobrado do inquilino soma esse valor com utilidades e IPTU repassados. Valor de mercado permanece separado para patrimônio, avaliação e IPTU.

Escopo: primeira revisão após integrar CSVs de imóveis, ações, aluguel e dividendos ao protótipo Godot.

## Decisões fechadas para o MVP

- O mapa completo de referência terá 22 bairros fictícios.
- O MVP jogável continua podendo usar um recorte menor do mapa, como a grade 8x8 atual, até existir navegação por bairros.
- Os nomes dos 22 bairros ficam oficiais como versão `0.1`, mas podem ser ajustados antes do primeiro release público.
- O jogo usará modelo híbrido:
  - valor de mercado em escala próxima da referência real de Natal/RN;
  - custo de construção reduzido para manter progressão jogável;
  - patrimônio usa valor de mercado;
  - caixa usa custo de construção.
- O aluguel residencial começa fixo em `1%` ao mês sobre o custo de construção ou aquisição como caixa efetivo.
- O aluguel bruto cobrado do inquilino soma aluguel-caixa, utilidades e IPTU.
- Fatores de demanda, classe e ocupação turística podem alterar a renda final depois que população/demanda entrar no MVP.
- Ações usam dividendos mensais médios no MVP, mesmo que no mundo real pagamentos sejam irregulares.
- Dividendos entram como renda passiva direta no caixa no MVP.

## Estado jogável atual

Valores principais:

- Caixa inicial: R$ 250.000,00.
- Lote inicial típico: R$ 50.000,00.
- Casa Simples:
  - custo de construção: R$ 85.000,00;
  - valor de mercado: R$ 309.375,00;
  - receita mensal: R$ 1.546,88;
  - custo mensal: R$ 1.237,50;
  - renda líquida mensal: R$ 309,38.

Fluxo mínimo possível:

1. Comprar lote por R$ 50.000,00.
2. Construir Casa Simples por R$ 85.000,00.
3. Sobra de caixa aproximada: R$ 115.000,00.
4. Patrimônio aumenta pelo valor de mercado do terreno e da construção.
5. Renda mensal líquida fica positiva, mas baixa.

## Avaliação

O fluxo está jogável como protótipo técnico. O jogador consegue comprar e construir sem quebrar o caixa inicial.

O retorno mensal líquido da Casa Simples é deliberadamente baixo. Isso evita crescimento explosivo cedo, mas pode deixar a progressão lenta se o jogo depender apenas de aluguel residencial.

Os valores de mercado estão altos o suficiente para parecerem inspirados em Natal/RN, mas os custos de construção foram escalados para caber no MVP. Essa separação é necessária porque o protótipo ainda não tem crédito, financiamento, leilões e capital externo.

## Riscos

- Progressão pode ficar lenta demais se o jogador depender só de renda líquida de imóveis.
- Patrimônio pode crescer muito rápido em comparação ao caixa, porque construção adiciona valor de mercado.
- Hotéis e pousadas ainda usam ocupação média fixa no `GameState`, não sazonalidade mensal real.
- Ações já têm catálogo e fórmula, mas ainda não têm UI, compra ou carteira do jogador.
- Ainda falta conectar bairros reais do CSV ao mapa visual 8x8.

## Recomendações para a próxima rodada

1. Criar carteira de ações simples no `GameState`.
2. Criar compra de ações por ticker e quantidade.
3. Processar dividendos no fechamento do mês.
4. Criar `neighborhood_id` em cada lote do mapa.
5. Aplicar preço de terreno por classe/bairro.
6. Revisar caixa inicial depois que existir financiamento ou leilão.

## Resultado

Balanceamento aprovado para seguir para o próximo bloco do MVP.

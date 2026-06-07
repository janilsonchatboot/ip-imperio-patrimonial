# Regras — Precificação, Avaliação e Negociação

Regra transversal relacionada aos módulos 4 e 13.

Importante: pela taxonomia vigente, Precificação, Avaliação e Negociação não é módulo oficial separado. Deve ser implementado dentro de Terrenos/Construções e Leilões/Mercado Secundário.

## Fórmula base

Para ativos que geram lucro:

```text
valor de venda = lucro anual líquido × 5
```

## Valorização e desvalorização imobiliária

O valor patrimonial de terreno/imóvel deve variar principalmente pelo estado do bairro:

- `urban_growth_score` representa valorização urbana do bairro e aumenta o valor do ativo.
- `decay_score` representa degradação da área e reduz o valor do ativo.
- População, ocupação, demanda comercial, demanda de serviços e empregos afetam receita, ocupação, vocação e risco operacional; não devem inflar o valor de mercado sozinhos.
- Compatibilidade de localização/vocação pode aplicar ajuste leve, mas não substitui valorização/degradação regional.

## Imóveis e Aluguéis

O aluguel-caixa depende do tipo de imóvel:

- Casa simples: 30% do salário mínimo base do ano, ajustado pela ocupação regional.
- Kitnets: unidades alugadas inteiras × 27% do salário mínimo base do ano.
- Condomínios simples: apartamentos alugados inteiros × 52% do salário mínimo base do ano.
- Demais imóveis residenciais ainda podem usar a regra de aluguel-caixa do catálogo enquanto não receberem fórmula própria.

Unidade/apartamento/casa alugada mantém o aluguel definido pela regra do imóvel. Exemplo: uma kitnet com 1 morador paga 1 aluguel de kitnet, não metade do aluguel; a utilidade pode ser menor porque acompanha consumo equivalente. Em casas, a quantidade de moradores altera utilidades, não a fórmula de aluguel já definida.

O bruto operacional exibido para imóveis residenciais por salário soma aluguel líquido + utilidades repassadas. IPTU permanece como conta/custo separado do proprietário.

## IPTU

IPTU é uma regra fiscal própria, calculada sobre o valor de venda atual do imóvel, não sobre custo de obra nem caixa do jogador. O valor de venda já inclui terreno + construção + valorização ou desvalorização do bairro/área. A alíquota é anual e o pagamento é distribuído em 12 parcelas mensais.

O valor do IPTU não muda a cada recálculo mensal. Na virada de ano, o jogo reavalia o valor de venda atual do imóvel, calcula o IPTU anual pela alíquota vigente e fixa a nova parcela mensal para os 12 meses daquele ano fiscal. Valorização ou desvalorização ocorrida durante o ano só afeta o IPTU na próxima virada anual.

Residencial:

- Residenciais: 0,6% ao ano do valor de venda atual, dividido por 12.

Comercial, turismo, hotelaria e negócios:

- Bairros fracos (`C`/`D`): 2,0% ao ano do valor do ativo, dividido por 12.
- Bairros médios (`B`): 2,5% ao ano do valor do ativo, dividido por 12.
- Bairros melhores (`A`/`S`): 3,0% ao ano do valor do ativo, dividido por 12.

Exemplo: um imóvel residencial com valor de venda de R$ 90.000 paga 0,6% ao ano, ou R$ 540 anuais, parcelados em R$ 45 mensais.

Utilidades e IPTU não são mais comprimidos na mesma fórmula: utilidades seguem o modelo operacional do ativo, enquanto IPTU segue a regra fiscal acima.

## Hotéis e prédios com unidades

Hotéis, condomínios e prédios com várias unidades usam regra diferente, considerando:

- unidades;
- ocupação;
- diária ou aluguel;
- custos;
- vacância;
- sazonalidade;
- lucro operacional;
- localização;
- gestão.

Nesses casos, ocupação, sazonalidade, demanda, vacância e gestão ajustam o valor efetivo.

## Negociação

- NPCs podem pedir 10% ou 20% acima do valor justo.
- Ativos estratégicos podem ter sobrepreço ainda maior.
- Jogador pode oferecer abaixo.
- Outros NPCs podem cobrir oferta.
- Oferta abaixo do preço pedido pode abrir disputa privada.

## Avaliação profissional

Consultores devem avisar se o ativo está acima ou abaixo do valor justo.

Depreciação considera queda populacional, má gestão, degradação, vacância, queda regional e custo de recuperação.

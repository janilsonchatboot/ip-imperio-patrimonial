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
- Kitnets: unidades ocupadas × 27% do salário mínimo base do ano.
- Condomínios simples: apartamentos ocupados × 52% do salário mínimo base do ano.
- Demais imóveis residenciais ainda podem usar a regra de aluguel-caixa do catálogo enquanto não receberem fórmula própria.

O bruto operacional exibido para imóveis residenciais por salário soma aluguel líquido + utilidades repassadas. IPTU permanece como conta/custo separado do proprietário.

## IPTU

IPTU é uma regra fiscal própria, calculada sobre o valor do ativo imobiliário, não sobre custo de obra nem caixa do jogador. A alíquota é anual e o pagamento é distribuído em 12 parcelas mensais.

Residencial:

- Bairros fracos (`C`/`D`): 0,6% ao ano do valor do ativo, dividido por 12.
- Bairros médios (`B`): 0,8% ao ano do valor do ativo, dividido por 12.
- Bairros melhores (`A`/`S`): 1,0% ao ano do valor do ativo, dividido por 12.

Comercial, turismo, hotelaria e negócios:

- Bairros fracos (`C`/`D`): 2,0% ao ano do valor do ativo, dividido por 12.
- Bairros médios (`B`): 2,5% ao ano do valor do ativo, dividido por 12.
- Bairros melhores (`A`/`S`): 3,0% ao ano do valor do ativo, dividido por 12.

Exemplo: uma casa simples avaliada em R$ 60.000 em bairro fraco paga 0,6% ao ano, ou R$ 360 anuais, parcelados em R$ 30 mensais.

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

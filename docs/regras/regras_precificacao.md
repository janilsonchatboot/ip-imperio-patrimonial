# Regras — Precificação, Avaliação e Negociação

Regra transversal relacionada aos módulos 4 e 13.

Importante: pela taxonomia vigente, Precificação, Avaliação e Negociação não é módulo oficial separado. Deve ser implementado dentro de Terrenos/Construções e Leilões/Mercado Secundário.

## Fórmula base

Para ativos que geram lucro:

```text
valor de venda = lucro anual líquido × 5
```

## Imóveis

Todos os imóveis usam aluguel-caixa base de cerca de 1% do custo de construção ou aquisição do ativo por mês.

O preço final cobrado do inquilino soma:

```text
aluguel_bruto = (custo_de_construcao_ou_aquisicao * 0,01) + utilidades + IPTU
```

No fechamento mensal, utilidades e IPTU entram como `pending_bills` do proprietário. Assim, depois de pagar as contas, o caixa efetivo do imóvel é o valor da fórmula de 1%. O valor de mercado segue separado para patrimônio, avaliação e IPTU.

Regra operacional:

- Residenciais: utilidades + IPTU não podem ultrapassar 55% do aluguel-caixa líquido.
- Comerciais, hotéis, pousadas e negócios até nível 3: não usam aluguel residencial; usam custo fixo mensal de utilidades + IPTU equivalente a 70% da base líquida (`custo_de_construcao_ou_aquisicao * 1%`), ajustada por demanda/sazonalidade quando aplicável.

Se demanda, sazonalidade ou ajuste de balanceamento reduzirem a base líquida, utilidades + IPTU são recalculados proporcionalmente para respeitar a regra da categoria.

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

Nesses casos, o 1% continua sendo a base de caixa, mas ocupação, sazonalidade, demanda, vacância e gestão ajustam o valor efetivo.

## Negociação

- NPCs podem pedir 10% ou 20% acima do valor justo.
- Ativos estratégicos podem ter sobrepreço ainda maior.
- Jogador pode oferecer abaixo.
- Outros NPCs podem cobrir oferta.
- Oferta abaixo do preço pedido pode abrir disputa privada.

## Avaliação profissional

Consultores devem avisar se o ativo está acima ou abaixo do valor justo.

Depreciação considera queda populacional, má gestão, degradação, vacância, queda regional e custo de recuperação.

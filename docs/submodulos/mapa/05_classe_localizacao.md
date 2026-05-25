# Submódulo 3.5 — Classe de Localização

## Responsabilidade

Classificar regiões e lotes em classes S, A, B, C e D.

A classe de localização representa qualidade territorial, valor de mercado, atratividade, potencial turístico/comercial e facilidade de gerar renda.

## Implementação atual

Parcial.

`neighborhoods.csv` contém classe imobiliária por bairro no campo `location_class`.

As classes atuais usadas nos dados são:

- `S`: regiões premium ou muito estratégicas;
- `A`: regiões valorizadas;
- `B`: regiões consolidadas ou medianas;
- `C`: regiões populares ou em desenvolvimento;
- `D`: regiões fracas, periféricas ou pouco atrativas.

Hoje a classe ainda não é aplicada aos lotes da grade 8x8.

## Integrações

- Preço de terreno.
- Valor de imóvel.
- Demanda.
- Turismo.
- Crédito e avaliação patrimonial.

## Pendências

- Ligar classe do bairro ao lote.
- Aplicar multiplicadores de classe no preço do terreno.
- Exibir classe na UI do lote.
- Usar classe em avaliação patrimonial, demanda, crédito, turismo e decisão de NPCs.
- Permitir que infraestrutura e desenvolvimento mudem valorização sem necessariamente mudar a classe-base.

## Critério de conclusão

O submódulo estará completo quando a classe de localização afetar preço, renda e decisão de construção.

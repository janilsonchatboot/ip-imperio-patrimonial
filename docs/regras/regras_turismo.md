# Regras — Turismo e Hotelaria

Módulos relacionados: 3, 6, 7, 8, 9, 10, 12 e 20.

## Regras centrais

- Turismo não tem receita linear.
- Hotéis dependem fortemente de localização turística.
- Hotel no meio da cidade sem atrativo pode existir, mas terá baixa ocupação.
- Hotéis performam melhor em praia, áreas turísticas, eventos, porto turístico, aeroporto, praças relevantes e comércio turístico.
- Turismo afeta hotéis, restaurantes, comércio turístico, transporte, aeroporto, porto, ferrovias, eventos, praias, utilidades e papéis turísticos.

## Capacidade

- Média definida: 4 pessoas por quarto/apartamento de hotel.
- Hotel 4 estrelas de referência: cerca de 240 quartos, capacidade aproximada de 960 hóspedes.
- Hotéis 1, 2 e 3 estrelas têm menor capacidade.
- Hotéis 5 estrelas têm maior capacidade e/ou diária superior.

## Sazonalidade

O motor usa 65% como ocupação de equilíbrio da receita turística mensal. A renda base do hotel/pousada primeiro é recalculada por demanda regional/localização; em seguida, o mês aplica `ocupacao_do_mes / 0,65` como multiplicador sazonal. Esse ajuste não deve acumular sobre meses anteriores.

| Período | Ocupação aproximada |
|---|---:|
| Alta estação/verão/fim de ano | 90% a 100% |
| Pós-verão | cerca de 50% |
| Baixa estação | 20% a 25% |
| Meio do ano/férias/feriados | 40% a 50% |
| Retorno à baixa | 20% a 25% |
| Subida para fim do ano | até 90% a 100% |

## Leitura econômica

- Ocupação constante de 100% indica demanda reprimida.
- 90% a 95% indica mercado forte ainda atendido.
- Baixa ocupação por vários ciclos indica excesso de oferta, má localização ou queda turística.
- Demanda reprimida inicial é registrada quando ocupação mensal fica em 90% ou mais e a demanda turística regional supera a capacidade turística do ativo.
- Hotéis, pousadas e ativos `seasonal_tourism` devem expor temporada, ocupação, multiplicador de receita e demanda reprimida para UI, Gazeta e decisões de NPC.

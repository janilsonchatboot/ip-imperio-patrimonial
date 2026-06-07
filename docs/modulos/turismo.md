# Módulo 9 — Turismo e Hotelaria

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 12.

## Responsabilidade

Controlar hotéis, pousadas, sazonalidade, ocupação turística, praias, eventos, alta/baixa temporada e demanda reprimida.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Hotéis e pousadas | `01_hoteis_pousadas.md` |
| 2 | Sazonalidade anual | `02_sazonalidade_anual.md` |
| 3 | Ocupação turística | `03_ocupacao_turistica.md` |
| 4 | Praias e atrativos | `04_praias_atrativos.md` |
| 5 | Eventos turísticos | `05_eventos_turisticos.md` |
| 6 | Demanda reprimida | `06_demanda_reprimida.md` |
| 7 | Integração com transportes | `07_integracao_transportes.md` |

## Implementação atual

- Parcial funcional.
- Bairros já possuem fator turístico, vocações costeiras/turísticas e demanda turística regional calculada pelo Módulo 6.
- O módulo de mapa já separa capacidade turística como submódulo territorial.
- `TourismSeasonProcessor` define a curva anual por mês e alimenta o resumo anual emitido pelo ciclo de ano.
- O ciclo mensal do `GameState` aplica sazonalidade em hotéis, pousadas e ativos `seasonal_tourism` depois do recálculo de renda por demanda regional.
- A renda turística usa ocupação de equilíbrio de 65%; alta temporada aumenta a receita efetiva, baixa temporada reduz, sem acumular multiplicadores de um mês para outro.
- Ativos e lotes recebem metadados de temporada, ocupação, multiplicador de receita e índice inicial de demanda reprimida.

## Pendências principais

- Integrar eventos turísticos, transportes, aeroporto/porto e atrativos especiais ao cálculo.
- Exibir ocupação, sazonalidade e demanda reprimida em UI dedicada.
- Refinar demanda reprimida com capacidade total regional, não apenas leitura inicial por ativo.
- Fazer NPCs reagirem narrativamente a notícias e ciclos turísticos além do score econômico já existente.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

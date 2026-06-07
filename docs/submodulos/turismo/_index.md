# Submódulos — Módulo 9 — Turismo e Hotelaria

Este índice organiza a documentação do Módulo 9 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar hotéis, pousadas, sazonalidade, ocupação turística, praias, eventos, alta/baixa temporada e demanda reprimida.

## Submódulos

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
- Hotéis/pousadas existem no catálogo de empreendimentos turísticos.
- Bairros já possuem fator turístico, vocações costeiras/turísticas e demanda turística regional.
- O módulo de mapa já separa capacidade turística como submódulo territorial.
- O ciclo mensal aplica sazonalidade de ocupação em ativos turísticos e registra temporada, ocupação, multiplicador e demanda reprimida inicial.

## Pendências macro

- Integrar eventos, transportes, atrativos especiais e renda turística avançada.
- Criar UI dedicada de turismo/hotelaria.
- Consolidar capacidade turística por bairro para demanda reprimida regional.

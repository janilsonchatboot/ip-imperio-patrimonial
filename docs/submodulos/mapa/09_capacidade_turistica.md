# Submódulo 3.9 — Capacidade Turística

## Responsabilidade

Controlar a capacidade turística das regiões, incluindo potencial hoteleiro, acomodações, fluxo turístico e saturação da faixa costeira.

## Implementação atual

Parcial documental.

O Documento Mestre define referência de:

| Elemento | Referência |
|---|---:|
| Capacidade hoteleira máxima | cerca de 60.000 acomodações/quartos |
| Rotatividade turística anual | cerca de 2.000.000 turistas/ano |

`neighborhoods.csv` já possui `tourism_factor`, e cada lote já recebe esse fator quando é configurado pelo `GameState`.

## Integrações

- Turismo e Hotelaria.
- Vocação regional.
- Construções.
- Demanda.
- UPT.
- Transportes e logística territorial.
- Gazeta.

## Pendências

- Calcular capacidade turística por região.
- Definir capacidade turística por tipo de construção.
- Integrar hotéis, pousadas, restaurantes e eventos.
- Relacionar turismo com sazonalidade anual.
- Criar alerta quando região turística estiver saturada ou subatendida.

## Critério de conclusão

O submódulo estará completo quando a capacidade turística limitar e orientar hotelaria, turismo, eventos e valorização costeira.

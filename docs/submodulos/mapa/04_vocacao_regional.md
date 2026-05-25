# Submódulo 3.4 — Vocação Regional

## Responsabilidade

Registrar a vocação principal de cada região.

Vocação regional indica o uso econômico natural ou recomendado da região: turismo, hotelaria, residencial, comércio, serviços, logística, institucional ou desenvolvimento futuro.

## Implementação atual

Parcial.

`neighborhoods.csv` contém vocações iniciais no campo `vocation`.

Exemplos atuais:

- `turismo_hotelaria`;
- `hoteis_restaurantes`;
- `residencial_premium`;
- `residencial_escritorios`;
- `pousadas_comercio`.

Hoje esses dados ainda não afetam preço, renda, demanda ou construção. Eles existem como base de balanceamento.

## Integrações

- Vocação Regional e Localização.
- População e demanda.
- Turismo.
- Negócios.
- Preço e renda.

## Pendências

- Aplicar vocação nas fórmulas de renda e demanda.
- Permitir mudança de vocação por desenvolvimento urbano.
- Exibir vocação ao jogador.
- Usar vocação para recomendar construções possíveis em cada lote.
- Integrar mudança de vocação com população, infraestrutura, turismo, reputação regional e ações de NPCs.

## Critério de conclusão

O submódulo estará completo quando a vocação regional afetar decisões econômicas e visualização do mapa.

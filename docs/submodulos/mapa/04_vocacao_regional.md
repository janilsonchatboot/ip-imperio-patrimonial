# Submódulo 3.4 — Vocação Regional

## Responsabilidade

Registrar a vocação principal de cada região.

Vocação regional indica o uso econômico natural ou recomendado da região: turismo, hotelaria, residencial, comércio, serviços, logística, institucional ou desenvolvimento futuro.

## Implementação atual

Parcial.

`neighborhoods.csv` contém vocações iniciais no campo `vocation`.

Exemplos atuais:

- `logistica_portuaria`;
- `residencial_costeiro`;
- `turismo_dunas`;
- `institucional_lazer`;
- `misto_turismo_servicos`;
- `turismo_hotelaria`.

Hoje a vocação já é ligada a cada lote e exibida no painel. Ela ainda não altera renda, demanda, recomendações de construção ou mudança dinâmica de vocação.

## Integrações

- Vocação Regional e Localização.
- População e demanda.
- Turismo.
- Negócios.
- Preço e renda.

## Pendências

- Aplicar vocação nas fórmulas de renda e demanda.
- Permitir mudança de vocação por desenvolvimento urbano.
- Usar vocação para recomendar construções possíveis em cada lote.
- Integrar mudança de vocação com população, infraestrutura, turismo, reputação regional e ações de NPCs.

## Critério de conclusão

O submódulo estará completo quando a vocação regional afetar decisões econômicas e visualização do mapa.

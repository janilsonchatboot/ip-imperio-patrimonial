# Submódulo 3.1 — Regiões e Bairros Fictícios

## Responsabilidade

Registrar bairros e regiões do mapa, mantendo a identidade territorial do jogo.

O Documento Mestre define que o mapa deve ser inspirado em Natal/RN, mas com nomes fictícios e identidade própria. As regiões devem sustentar praias, áreas turísticas, zonas residenciais, zonas comerciais, polos logísticos, áreas institucionais e áreas de desenvolvimento futuro.

## Implementação atual

Parcial.

Há dados em:

- `data/balance/neighborhoods.csv`
- `data/balance/json/neighborhoods.json`

Campos atuais da tabela:

- `id`
- `name`
- `inspiration`
- `location_class`
- `price_m2`
- `vocation`
- `zone`
- `market_demand`
- `tourism_factor`

O código ainda não usa esses bairros para gerar a grade 8x8. Hoje o mapa visual cria lotes genéricos.

## Campos planejados para Region

Pelo Documento Mestre, uma região deve evoluir para conter:

- `id`;
- `nome`;
- `UPT_total`;
- `UPT_ocupada`;
- `populacao`;
- `capacidade_residencial`;
- `vocacao_atual`;
- `classe_turistica`;
- `classe_comercial`;
- `classe_logistica`;
- `infraestrutura`;
- `reputacao_regional`;
- `fluxo`;
- `demanda_comercial`;
- `demanda_turistica`;
- `valorizacao`.

## Integrações

- Mapa visual.
- Terrenos.
- Vocação regional.
- Demanda.
- Preço por classe.

## Pendências

- Ligar cada lote a um `neighborhood_id`.
- Exibir bairro/região na interface.
- Definir recorte visual dos 22 bairros no mapa.
- Criar estrutura `Region` em dados/código.
- Calcular UPT, população, demanda, fluxo e valorização por região.
- Persistir estado regional.

## Critério de conclusão

O submódulo estará completo quando todo lote pertencer a uma região/bairro identificável.

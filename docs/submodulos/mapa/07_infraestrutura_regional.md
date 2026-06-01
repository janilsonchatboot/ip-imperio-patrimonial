# Submódulo 3.7 — Infraestrutura Regional

## Responsabilidade

Representar qualidade e disponibilidade de infraestrutura em cada região.

## Implementação atual

Parcial funcional inicial.

O Documento Mestre inclui infraestrutura como campo de `Region` e como fator de desenvolvimento urbano. Infraestrutura deve influenciar valor, demanda, turismo, logística, risco e viabilidade de negócios.

Primeira implementação ativa:

- `data/balance/road_infrastructure.csv` define infraestrutura viária por bairro;
- `GameState` carrega o CSV e injeta os campos nos bairros, preservando-se como orquestrador fino;
- `MapState.create_lot_config()` propaga `road_access`, `street_quality`, `main_access`, `local_road_type`, `main_road_type`, `unlock_road_type` e `logistics_access` para cada lote;
- `MapState` calcula fatores derivados de leitura territorial: `road_value_factor`, `road_demand_factor` e `logistics_access_factor`;
- `MapGenerator` desenha uma camada `RoadLayer` com ruas locais, avenidas e acessos especiais.

Infraestrutura também funciona como gatilho de desbloqueio territorial. Ponte, saneamento, corredor logístico, parque, linha de transporte e estrada costeira não são apenas decoração; eles justificam liberar o próximo bairro ou uma nova fatia de 25% da UPT.

## Métricas planejadas

Métricas iniciais sugeridas:

- energia;
- água;
- saneamento;
- internet/telecom;
- acesso viário;
- transporte público/logístico;
- segurança;
- serviços públicos.

O MVP viário usa:

- `road_access`: tipo de acesso dominante do bairro;
- `street_quality`: escala `0-100`;
- `main_access`: `0/1`, indicando ligação por avenida/acesso principal;
- `logistics_access`: escala `0-100`;
- tipos visuais: `rua_simples`, `avenida`, `estrada_costeira`, `ponte_acesso`, `corredor_logistico` e `via_portuaria`.

## Integrações

- Mapa visual: camada `RoadLayer`.
- Desbloqueio territorial: projetos de ponte, estrada costeira, via portuária e corredor logístico.
- Turismo.
- Logística.
- Demanda.
- Valorização imobiliária.

## Pendências

- Integrar energia, água, saneamento, internet, transporte e acesso.
- Aplicar os fatores `road_value_factor`, `road_demand_factor` e `logistics_access_factor` nos cálculos econômicos onde fizer sentido.
- Evoluir dados iniciais por bairro com energia, saneamento, telecom e serviços.
- Exibir infraestrutura no painel regional.
- Integrar falhas/melhorias de infraestrutura com Gazeta e notificações.
- Conectar conclusão visual de obra viária com `region_unlock_rules.csv` de forma mais explícita no mapa.

## Critério de conclusão

O submódulo estará completo quando infraestrutura regional influenciar valor, renda, demanda e tipos de construção viáveis.

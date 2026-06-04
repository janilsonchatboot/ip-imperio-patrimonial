# Apoio do Módulo 3 — Desbloqueio de bairros por projetos urbanos

## Responsabilidade

Transformar a expansão territorial em gameplay urbano.

Este documento complementa o submódulo `3.6 — Áreas bloqueadas e desbloqueáveis`: a regra de liberação continua sendo bairro por bairro, com cerca de `25%` da UPT do bairro por rodada, mas a abertura de novos bairros deve nascer de uma causa territorial clara.

## Regra consolidada

O IP não deve liberar um bairro apenas porque o jogador juntou dinheiro ou avançou de nível.

O fluxo preferencial é:

```text
bairro inicial em uso
-> compra, construção, população, demanda ou disputa local
-> maturidade territorial ou gargalo urbano
-> projeto de acesso, infraestrutura, transporte, reputação ou turismo
-> novo bairro entra em prévia/desbloqueio parcial
-> primeira fatia de 25% da UPT é liberada
```

O bairro seguinte pode continuar parcialmente bloqueado até novos lotes, interesses, leilões ou projetos abrirem outras fatias.

## Início da cidade

O mapa começa pelo bairro mais barato, não pelos primeiros índices do grid.

Regra atual:

- ordenar bairros por classe mais baixa, menor preço base, menor demanda e ID estável;
- liberar a primeira fatia de `25%` da UPT do bairro inicial da grade visual 50x40;
- priorizar setores compactos de 4x4 antes de preço/classe, para a liberação aparecer como quadra jogável e não como lotes soltos;
- manter o restante do bairro bloqueado;
- liberar o próximo bairro também por projeto/fatia de `25%`.

Estado atual de dados:

- primeiro bairro jogável: `Nova Esperança`;
- primeira conexão natural: `Nova Esperança -> Parque dos Coqueiros`;
- a exigência antiga de `50%` de ocupação para essa primeira expansão foi removida.

## Tipos de desbloqueio

| Tipo | Exemplos | Uso no IP |
|---|---|---|
| Maturidade territorial | UPT ocupada, população, demanda | Expansão natural de bairros iniciais |
| Acesso físico | ponte, estrada, balsa, túnel | Regiões separadas por rio, lagoa, porto ou relevo |
| Transporte urbano | terminal, linha costeira, ferrovia, bonde | Bairros distantes, populosos ou turísticos |
| Infraestrutura básica | água, energia, saneamento, drenagem | Residencial, comércio e turismo com risco urbano |
| Infraestrutura verde | parque, praça, recuperação ambiental | Bairros residenciais, premium e turísticos |
| Institucional | autorização, reputação, acordo público | Centro Imperial, áreas nobres e concessões |
| Logístico/turístico | porto, marina, estrada costeira, aeroporto | Turismo, hotelaria e negócios logísticos |

## Dados criados

Arquivos de balanceamento:

- `data/balance/region_adjacency.csv`
- `data/balance/region_unlock_rules.csv`
- `02_godot_project/ip---imperio-patrimonial/data/balance/region_adjacency.csv`
- `02_godot_project/ip---imperio-patrimonial/data/balance/region_unlock_rules.csv`

`region_adjacency.csv` define quais bairros podem se conectar.

`region_unlock_rules.csv` define o projeto ou requisito que libera a próxima região e qual percentual inicial de UPT deve abrir.

## Regras de adaptação

- Os IDs devem sempre existir em `neighborhoods.csv`.
- `unlock_target` representa o próximo bairro candidato, não uma macroparte inteira do mapa.
- `area_release_percent` deve começar em `0.25`, alinhado à regra atual de fatia por bairro.
- Custo e duração `0` indicam maturidade/reputação sem obra física.
- Projetos com custo e duração entram em `region_unlock_projects`, avançam no ciclo diário e liberam a fatia territorial ao concluir.

## Processador implementado

Arquivo:

- `scripts/map/region_unlock_processor.gd`
- `scripts/map/region_unlock_flow_processor.gd`

Responsabilidade:

- ler adjacências e regras;
- avaliar bairros bloqueados contra mapa, UPT, população, reputação, infraestrutura e eventos;
- retornar projetos disponíveis, projetos em andamento e desbloqueios concluídos;
- não emitir eventos diretamente.
- aplicar custo, transação e liberação de lote pelo `RegionUnlockFlowProcessor`, devolvendo payloads para o `GameState` apenas emitir eventos.

Fluxo esperado:

```text
GameState
-> RegionUnlockProcessor.get_available_projects(...)
-> GameState.start_region_unlock_project(...)
-> RegionUnlockProcessor.process_projects(...)
-> RegionUnlockFlowProcessor aplica custo, conclui projeto e libera 25% da UPT alvo
-> GameState aplica o resultado no estado e emite eventos
-> UI, Gazeta e notificações atualizam
```

## APIs públicas

- `GameState.get_available_region_unlock_projects(participant_id)`
- `GameState.get_region_expansion_visual_states(participant_id)`
- `GameState.get_region_expansion_visual_state(neighborhood_id, participant_id)`
- `GameState.start_region_unlock_project(project_id, participant_id)`
- `GameState.get_region_unlock_projects_snapshot()`
- `GameState.get_region_unlock_rules()`
- `GameState.get_region_adjacency_rows()`

## Reflexo visual no mapa

O mapa 50x40 já possui o modo `expansion` no `MapModeSelector`.

Nesse modo:

- bairro de origem com projeto possível aparece como origem territorial;
- bairro alvo disponível para projeto aparece em azul/ciano;
- bairro com projeto ativo aparece em amarelo/laranja;
- bairro já desbloqueado por projeto aparece em verde;
- bairros sem leitura de expansão permanecem neutros ou bloqueados.

`MapGenerator` escuta `region_unlock_project_started`, `region_unlocked` e `regional_infrastructure_updated` para atualizar os lotes quando um projeto territorial muda de estado.

## Eventos implementados

- `region_unlock_project_started`
- `region_unlocked`
- `regional_infrastructure_updated`

## Eventos ainda planejados

- `region_unlock_available`

## Critério de conclusão

Este apoio estará completo quando o jogador puder ver na UI por que um bairro está bloqueado, qual projeto ou requisito libera a próxima fatia, iniciar/concluir o projeto e receber a liberação de 25% da UPT do bairro alvo.

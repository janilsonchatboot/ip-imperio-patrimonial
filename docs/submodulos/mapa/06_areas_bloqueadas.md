# Submódulo 3.6 — Áreas Bloqueadas e Desbloqueáveis

## Responsabilidade

Controlar regiões ou lotes ainda indisponíveis para aquisição.

## Implementação atual

Parcial.

O mapa começa pelo bairro mais barato (`Nova Esperança`) e libera a primeira fatia operacional de `25%` da UPT desse bairro. Os demais bairros começam bloqueados ou cobertos como prévia territorial.

## Referência de planejamento

O Império deve liberar poucos terrenos por vez. Áreas melhores podem exigir reputação, progresso ou interesse explícito.

Regra do Documento Mestre:

- a expansão territorial é **bairro por bairro**, não por liberação em massa de uma macroparte do mapa;
- áreas bloqueadas não disponibilizam seus terrenos para leilão até serem desbloqueadas;
- quando uma área é desbloqueada, o Império não anuncia todos os terrenos de uma vez;
- cada rodada de liberação abre aproximadamente `25%` da área/UPT total do bairro;
- os primeiros terrenos liberados devem ser os piores ou menos estratégicos da área;
- terrenos melhores ficam disponíveis para convocação de leilão quando jogador ou NPC manifesta interesse;
- com reputação e títulos maiores, o jogador pode receber avisos diferenciados sobre terrenos melhores.

Interpretação consolidada para o IP:

- `região` e `área`, neste submódulo, devem ser tratadas operacionalmente como bairro/região do CSV;
- imagens de referência com "Parte 1" e "Parte 2" representam visão territorial total e expansão de longo prazo, mas a jogabilidade desbloqueia bairros individualmente;
- um bairro desbloqueado pode ficar em estado parcial, liberando cerca de 25% da UPT do bairro por vez;
- a disponibilidade econômica do bairro deve avançar por lotes, leilões e interesses, não por abertura total instantânea.
- o desbloqueio de um novo bairro deve ter causa territorial clara: maturidade local, acesso físico, transporte, infraestrutura básica, infraestrutura verde, reputação institucional, turismo ou logística.

## Projetos de desbloqueio

A regra de 25% por bairro continua sendo a unidade de liberação. O projeto de desbloqueio define apenas quando e por que o próximo bairro pode entrar em `preview` ou `released_partial`.

Dados criados para essa camada:

- `region_adjacency.csv`: conecta bairros e informa o tipo de bloqueio territorial.
- `region_unlock_rules.csv`: define requisito, custo, duração, tipo de projeto e percentual inicial de UPT liberada.

Exemplos adaptados ao IP:

| Origem | Alvo | Gatilho | Projeto |
|---|---|---|---|
| `nova_esperanca` | `parque_dos_coqueiros` | maturidade territorial | crescimento natural |
| `jardim_das_palmeiras` | `vale_verde` | infraestrutura verde | parque de bairro |
| `rio_claro` | `lagoa_clara` | acesso físico | ponte |
| `porto_azul` | `distrito_das_dunas` | logística | avenida portuária |
| `dunas_do_sol` | `mar_serena` | infraestrutura básica | saneamento costeiro |
| `centro_imperial` | `alto_do_farol` | reputação institucional | aprovação pública |

Detalhamento complementar: `docs/submodulos/mapa/11_desbloqueio_bairros_projetos.md`.

## Estados planejados

Estados mínimos para região:

- `locked`: região bloqueada;
- `preview`: região visível, mas sem aquisição;
- `released_partial`: poucos terrenos liberados;
- `released`: região liberada gradualmente;
- `mature`: região com mercado ativo e disputa privada.

Observação: estes estados são por bairro/região. Um mapa maior pode conter várias partes visuais, mas cada bairro mantém seu próprio estado de liberação.

Estados mínimos para lote:

- `blocked`;
- `public`;
- `in_auction`;
- `private`;
- `owned`.

## Funções atuais

- `MapState.unlock_next_lots_for_region(map_lots, neighborhood_id, count)`
- `MapState.unlock_next_area_batch_for_region(map_lots, neighborhood_id, area_percent)`
- `MapState.manifest_interest_in_lot(map_lots, lot_id, participant)`
- `GameState.unlock_next_lots_for_region(neighborhood_id, count)` como fachada pública
- `GameState.unlock_next_area_batch_for_region(neighborhood_id, area_percent)` como fachada pública
- `GameState.manifest_interest_in_lot(lot_id, participant_id)` como fachada pública

`unlock_next_lots_for_region()` libera uma quantidade pontual de lotes bloqueados, mantendo compatibilidade com fluxos específicos.

`unlock_next_area_batch_for_region()` é a regra padrão de expansão territorial: calcula 25% da UPT total do bairro e libera lotes bloqueados em ordem de prioridade até atingir esse loteamento mínimo. A prioridade começa por setores compactos de 4x4, para a interface parecer uma quadra/recorte físico do bairro, e dentro do setor usa classe mais baixa, preço menor e `lot_id` estável.

`manifest_interest_in_lot()` verifica reputação institucional mínima por classe do lote e libera o lote solicitado quando a exigência é cumprida:

| Classe | Reputação institucional mínima |
|---|---:|
| S | 70 |
| A | 40 |
| B | 10 |
| C | 0 |
| D | -25 |

## Integrações

- Leilões públicos.
- Governança.
- Reputação.
- Progressão.
- Notificações.

## Pendências

- Integrar com leilões e UI.
- Integrar avisos diferenciados por reputação/títulos.
- Persistir estado de bloqueio por região e lote.
- Persistir estado de liberação por bairro, separando bairro bloqueado, bairro em prévia, bairro parcialmente liberado e bairro maduro.
- Persistir histórico de interesses e desbloqueios.
- Fazer a manifestação de interesse acionar o fluxo de leilão público imperial já existente no Módulo 13.
- Exibir na UI os projetos disponíveis de `RegionUnlockProcessor` e o andamento de `region_unlock_projects`.

## Critério de conclusão

O submódulo estará completo quando áreas bloqueadas impedirem aquisição até uma regra clara de desbloqueio.

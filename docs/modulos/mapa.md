# Módulo: Mapa, Regiões e UPT

Responsabilidades:

- Registro de regiões e terrenos
- Gestão de UPT (Unidade de Parcela Territorial)
- Áreas desbloqueáveis e vocação regional
- Integração com visual de mapa e estados visuais de ativos

O Módulo 3 é a base territorial do jogo. Ele não decide sozinho compra, construção, renda, população ou turismo, mas fornece o espaço onde esses sistemas atuam: região, lote, classe, vocação, UPT, bloqueio e leitura visual.

## Submódulos oficiais

| # | Submódulo | Status | Documentação |
|---:|---|---|---|
| 1 | Regiões e bairros fictícios | Parcial | [Abrir](../submodulos/mapa/01_regioes_bairros.md) |
| 2 | Terrenos e lotes | Parcial | [Abrir](../submodulos/mapa/02_terrenos_lotes.md) |
| 3 | UPT total, ocupada e disponível | Parcial | [Abrir](../submodulos/mapa/03_upt_total_ocupada.md) |
| 4 | Vocação regional | Parcial | [Abrir](../submodulos/mapa/04_vocacao_regional.md) |
| 5 | Classe de localização | Parcial | [Abrir](../submodulos/mapa/05_classe_localizacao.md) |
| 6 | Áreas bloqueadas e desbloqueáveis | Parcial | [Abrir](../submodulos/mapa/06_areas_bloqueadas.md) |
| 7 | Infraestrutura regional | Não implementado | [Abrir](../submodulos/mapa/07_infraestrutura_regional.md) |
| 8 | Capacidade residencial | Parcial documental | [Abrir](../submodulos/mapa/08_capacidade_residencial.md) |
| 9 | Capacidade turística | Parcial documental | [Abrir](../submodulos/mapa/09_capacidade_turistica.md) |
| 10 | Mapa visual | Parcial | [Abrir](../submodulos/mapa/10_mapa_visual.md) |

## Regra UPT v0.1

UPT significa **Unidade de Parcela Territorial**. É uma métrica abstrata de ocupação do mapa, não uma área física em m².

Referência do mapa completo:

- capacidade territorial total: `6.000 UPT`;
- capacidade residencial/econômica principal: `5.000 UPT`;
- margem estrutural para governo, infraestrutura, instituições e ativos especiais: `1.000 UPT`.

Fórmula:

```text
percentual_do_mapa = UPT_ocupada / 6000 * 100
```

Exemplo:

```text
10 UPT / 6000 = 0,1667% do mapa completo
```

## Tipos de lote

Fonte de dados: `data/balance/upt.csv`.

| Tipo | Capacidade | Uso inicial |
|---|---:|---|
| Lote Micro | 1 UPT | kitnet, casa simples, loja pequena ou sala comercial |
| Lote Pequeno | 2 UPT | casa média ou apartamento médio |
| Lote Médio | 4 UPT | apartamento premium ou mercado de bairro |
| Lote Grande | 8 UPT | pousada simples e ativos médios |
| Lote Estratégico | 12 UPT | hotel pequeno e ativos raros |

## UPT por imóvel

Fonte de dados: `data/balance/property_types.csv`.

| Imóvel | UPT |
|---|---:|
| Kitnet Simples | 1 |
| Casa Simples | 1 |
| Casa Média | 2 |
| Apartamento Médio | 2 |
| Apartamento Premium | 3 |
| Loja Pequena | 1 |
| Sala Comercial | 1 |
| Mercado de Bairro | 4 |
| Pousada Simples | 6 |
| Hotel Pequeno | 12 |

## Regra de construção

Uma construção só pode entrar em um lote se:

```text
upt_cost_do_imovel <= upt_capacity_do_lote
```

No protótipo atual, a grade 8x8 já carrega tipos de lote a partir de `upt.csv`, distribuindo lotes micro, pequenos, médios, grandes e estratégicos conforme a classe do bairro.

## Implementação atual

- `scripts/map/map_generator.gd` cria mapa 3D em grade 8x8.
- `scripts/map/lot.gd` representa cada lote clicável.
- `scenes/map/Map.tscn` e `scenes/map/LandPlot.tscn` são as cenas-base do mapa.
- Cada lote possui `lot_id`, preço, status, dono, bairro, classe, vocação, zona, tipo de lote, UPT total e UPT ocupada.
- A construção respeita `upt_cost <= upt_capacity`.
- O painel de lote mostra bairro, preço, classe, status, dono, tipo, construção, vocação, zona e UPT.
- `data/balance/neighborhoods.csv` contém 22 bairros/regiões fictícias com classe, vocação, zona, demanda e fator turístico.
- A lista de bairros v0.2 segue a imagem de referência do mapa base inspirado em Natal/RN: Porto Azul, Nova Redinha, Dunas do Sol, Jardim Potengi, Mar Serena, Mirante Azul, Vale Verde, Rio Claro, Lagoa Clara, Alto do Farol, Centro Imperial, Jardim das Palmeiras, Bela Enseada, Costa Clara, Praia Bela, Vila Atlântica, Morada do Vento, Parque dos Coqueiros, Ponta Dourada, Nova Esperança, Recanto das Pontes e Distrito das Dunas.
- `data/balance/upt.csv` define tipos de lote e capacidade UPT.
- O preço do terreno usa bairro, `price_m2`, classe, demanda e UPT do tipo de lote.
- O estado básico do mapa entra no save em `map.lots`.
- A regra inicial libera apenas 3 lotes públicos; os demais começam bloqueados para aquisição.
- `GameState.get_map_upt_summary()` calcula UPT total, ocupada e disponível no mapa.
- `GameState.get_region_upt_summary(neighborhood_id)` calcula UPT por bairro/região.
- `GameState.unlock_next_lots_for_region(neighborhood_id, count)` libera os próximos lotes bloqueados mais baratos da região.
- `GameState.manifest_interest_in_lot(lot_id, participant_id)` aplica uma regra inicial de interesse com exigência de reputação institucional por classe e libera o lote solicitado quando a exigência é cumprida.

## Feito nesta rodada documental

- Submódulos do Módulo 3 revisados e ampliados.
- Criado índice próprio em `docs/submodulos/mapa/_index.md`.
- Documentadas as fontes de dados usadas por regiões, lotes, UPT, vocação, classe e capacidades.
- Registrado com clareza o que já existe no Godot e o que ainda é apenas dado/documentação.
- Corrigida a árvore de módulos para separar `Capacidade residencial` e `Capacidade turística`, conforme o Documento Mestre.

## Feito nesta rodada de código

- `GameState` passou a carregar `neighborhoods.csv`.
- `GameState.create_lot_config()` gera configuração territorial por lote.
- Cada lote passa a receber `neighborhood_id`, nome do bairro, classe, vocação, zona, demanda, fator turístico e tipo de lote.
- O preço do terreno passou a ser calculado por bairro, classe, demanda e UPT.
- O mapa começa com 3 lotes disponíveis e os demais bloqueados.
- O estado dos lotes passa a ser salvo em `map.lots`.
- O painel de lote mostra bairro, classe, vocação, zona, dono e tipo.
- O mapa ganhou resumo UPT por mapa e por região.
- Áreas bloqueadas podem liberar lotes gradualmente por região, escolhendo os terrenos mais baratos primeiro.
- Manifestação de interesse em lote bloqueado já verifica reputação institucional mínima conforme classe do lote.

## Pendências principais

- Integrar a manifestação de interesse com UI, notificações e futuro leilão público.
- Persistir também histórico de desbloqueios e interesses, não só o estado final dos lotes.
- Integrar infraestrutura regional, transportes e capacidades ao valor, renda, demanda e turismo.
- Melhorar representação visual de bairros, classes, vocações e bloqueios.
- Criar relatórios visuais de UPT por região.

## Itens territoriais de apoio

Transportes e logística territorial não aparecem como submódulo explícito na lista 7.6 do Documento Mestre. No projeto, eles ficam documentados como apoio em `docs/submodulos/mapa/apoio_transportes_logistica.md`, porque influenciam mapa, turismo, utilidades, negócios e vocação regional.

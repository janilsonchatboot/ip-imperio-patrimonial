---
tipo: modulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 3
modulo_nome: Mapa, Regiões e UPT
documento_normativo: true
implementacao: parcial_funcional
---

# Módulo 3 — Mapa, Regiões e UPT

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/submodulos/mapa/_index|Submódulos — Módulo 3]]
- [[docs/regras/_index|Índice de Regras]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]
- [[PAINEL_IP|PAINEL_IP]]

---

# Responsabilidade

Controlar a base territorial do jogo.

O Módulo 3 é responsável por:

- registro de regiões;
- bairros fictícios;
- lotes;
- terrenos;
- UPT;
- vocação regional;
- classe de localização;
- áreas bloqueadas e desbloqueáveis;
- leitura territorial usada por construção, leilões, população, demanda, turismo, negócios e estados visuais;
- integração com o mapa visual.

O Módulo 3 é a base espacial do IP.

Ele não decide sozinho compra, construção, renda, população, turismo ou leilões, mas fornece o território onde esses sistemas atuam.

---

# Regra consolidada

O mapa deve fornecer dados territoriais confiáveis para os demais módulos.

Cada lote deve carregar informações suficientes para que outros sistemas possam calcular:

- preço;
- vocação;
- classe;
- demanda;
- fator turístico;
- UPT total;
- UPT ocupada;
- disponibilidade;
- bloqueio;
- dono;
- construção;
- estado visual;
- elegibilidade para construção;
- elegibilidade para leilão;
- impacto econômico regional.

O Módulo 3 não deve centralizar regras econômicas profundas.

Ele fornece contexto territorial.

---

# Submódulos oficiais

| # | Submódulo | Documento | Status |
|---:|---|---|---|
| 1 | Regiões e bairros fictícios | [[docs/submodulos/mapa/01_regioes_bairros|3.1 — Regiões e bairros fictícios]] | Parcial funcional |
| 2 | Terrenos e lotes | [[docs/submodulos/mapa/02_terrenos_lotes|3.2 — Terrenos e lotes]] | Parcial funcional |
| 3 | UPT total, ocupada e disponível | [[docs/submodulos/mapa/03_upt_total_ocupada|3.3 — UPT total, ocupada e disponível]] | Parcial funcional |
| 4 | Vocação regional | [[docs/submodulos/mapa/04_vocacao_regional|3.4 — Vocação regional]] | Parcial funcional |
| 5 | Classe de localização | [[docs/submodulos/mapa/05_classe_localizacao|3.5 — Classe de localização]] | Parcial funcional |
| 6 | Áreas bloqueadas e desbloqueáveis | [[docs/submodulos/mapa/06_areas_bloqueadas|3.6 — Áreas bloqueadas e desbloqueáveis]] | Parcial funcional |
| 7 | Infraestrutura regional | [[docs/submodulos/mapa/07_infraestrutura_regional|3.7 — Infraestrutura regional]] | Pendente/parcial |
| 8 | Capacidade residencial | [[docs/submodulos/mapa/08_capacidade_residencial|3.8 — Capacidade residencial]] | Parcial documental |
| 9 | Capacidade turística | [[docs/submodulos/mapa/09_capacidade_turistica|3.9 — Capacidade turística]] | Parcial documental |
| 10 | Mapa visual | [[docs/submodulos/mapa/10_mapa_visual|3.10 — Mapa visual]] | Parcial funcional |
| 11 | Desbloqueio de bairros e projetos | [[docs/submodulos/mapa/11_desbloqueio_bairros_projetos|3.11 — Desbloqueio de bairros e projetos]] | Parcial funcional |
| 12 | Sistema de navegação do mapa | [[docs/submodulos/mapa/12_sistema_navegacao_mapa|3.12 — Sistema de navegação do mapa]] | Parcial funcional avançado |
| 13 | Organização de bairros e quadras | [[docs/submodulos/mapa/13_organizacao_bairros_quadras|3.13 — Organização de Bairros e Quadras]] | Parcial funcional |

---

# Estado atual

Status geral: **parcial funcional**.

O mapa já possui implementação jogável inicial.

Atualmente:

- o mapa 3D é gerado em grade visual 50x40;
- os lotes são clicáveis;
- cada lote possui `lot_id`;
- cada lote possui preço;
- cada lote possui status;
- cada lote possui dono;
- cada lote possui bairro/região;
- cada lote possui classe;
- cada lote possui vocação;
- cada lote possui zona;
- cada lote possui tipo de lote;
- cada lote possui UPT total;
- cada lote possui UPT ocupada;
- a construção respeita `upt_cost <= upt_capacity`;
- o mapa visual possui `StrategicLandmarks`, incluindo malha institucional do Governo Imperial: posto local no bairro inicial, órgãos principais em bairros estratégicos e unidades distritais nos demais;
- `StrategicLandmarkLayerBuilder` assenta marcos em um lote visual dentro do miolo de quadra mais próximo do anchor declarado, evitando praça/prédio sobre ruas locais após a malha 2/3 e impedindo que órgãos compactos ocupem vários lotes;
- marcos de bairros sem detalhe/foco não são instanciados como nós 3D; marcos locais do bairro inicial usam footprint compacto para não consumir lotes demais;
- `StrategicLandmarkProgressProcessor` controla planejado -> em obra -> concluído para marcos estratégicos/cívicos/governamentais; ao entrar em bairro ativo/desbloqueado, o marco vira obra institucional do Império por 60 a 90 dias e só depois aparece como marco ativo com ambientação conforme propósito;
- o bairro inicial possui guia ativo em [[docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial|Guia — Refinamento visual do bairro inicial]];
- o painel de lote exibe dados territoriais;
- o mapa visual usa modo padrão por propriedade/status e prepara modos separados para bairro, vocação, classe, UPT, atividade, expansão e valorização;
- o HUD possui seletor de modo visual do mapa: Propriedade, Bairro, Obras, Valor e Gestão;
- o modo Valor renderiza heatmap regional por bairro, calculado a partir de valor de mercado atual contra base/preço dos lotes, com rótulo de fator de valorização;
- o heatmap regional responde a eventos de população/receita marcando overlays como sujos, sem reconstruir ruas, quadras ou lotes;
- o mapa exibe guias territoriais iniciais de costa, rio, porto e aeroporto;
- o mapa desenha `RoadLayer` com ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária;
- ruas e calçadas já aparecem visualmente no bairro inicial, com avenidas principais, ruas locais, ruas perimetrais e margens de calçada;
- as ruas locais do bairro detalhado alternam espaçamentos 2/3 por bairro/eixo para reduzir a grade visual rígida;
- o mapa desenha `QuadraLayer` para leitura visual de quadras, sem alterar domínio de lotes ou UPT;
- a leitura atual de quadra alterna agrupamentos visuais 2x2, 3x2 e 2x3 dentro do mesmo bairro, com recortes e miolos deslocados para reduzir retângulos rígidos;
- `QuadraLayer` instancia quadras apenas em bairros detalhados/liberados/focados; bairros totalmente bloqueados ficam como `RegionCovers`;
- `NeighborhoodSectorLayer` usa setores visuais assimétricos para liberado, próxima abertura e bloqueado;
- construções usam recuo dentro do lote para não invadir rua/calçada, com área de implantação menor em lotes simples e em lotes mesclados;
- fachadas básicas possuem portas, vitrines, janelas e acesso/calçada interna; a orientação usa a frente visual do lote/conjunto calculada pelos mesmos limites locais 2/3 de `RoadLayerBuilder`;
- o mapa aplica LOD visual por distância de câmera: distante para cidade/quadras, médio para quadras/lotes e próximo para lote/construção/marcadores;
- o mapa usa carregamento visual por bairro/chunk: bairro desbloqueado/focado recebe detalhe, bairros bloqueados permanecem simplificados/congelados;
- `MapGenerator` faz bootstrap visual em fases: cria o necessário para a primeira leitura do bairro/lotes e distribui `RoadLayer`, setores, quadras, capas, contexto, marcos e overlays pelos frames seguintes;
- cada bairro possui dados iniciais de malha viária por `road_infrastructure.csv`;
- cada lote recebe `road_access`, `street_quality`, `main_access`, `local_road_type`, `main_road_type`, `unlock_road_type`, `logistics_access` e fatores derivados de valor/demanda/logística;
- o mapa possui navegação operacional de câmera: pan, zoom, rotação, foco no lote selecionado, foco em bairro via painel regional e retorno ao centro;
- o mapa atualiza visualmente compra, obra, leilão e mudança de estado via eventos;
- obras em andamento possuem progresso visual por altura/fase e painel de lote mostra percentual e dias restantes;
- bairros/regiões são carregados de CSV;
- adjacência e projetos de desbloqueio territorial são carregados de CSV;
- parte dos lotes começa disponível;
- a maioria dos lotes começa bloqueada;
- áreas bloqueadas podem ser liberadas gradualmente por bairro/região;
- `RegionUnlockProcessor` avalia projetos de desbloqueio e andamento;
- `RegionUnlockFlowProcessor` aplica custo, transação e conclusão de projeto, liberando 25% da UPT do bairro alvo sem concentrar essa regra no `GameState`;
- manifestação de interesse em lote bloqueado já verifica reputação institucional mínima conforme classe do lote;
- o estado dos lotes é salvo em `map.lots`;
- projetos territoriais em andamento são salvos em `map.region_unlock_projects`.

---

# Implementação relacionada

## Arquivos principais

- [[02_godot_project/ip---imperio-patrimonial/scripts/map/map_generator.gd|map_generator.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/lot.gd|lot.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/map_state.gd|map_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/region_unlock_processor.gd|region_unlock_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/region_unlock_flow_processor.gd|region_unlock_flow_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scenes/map/Map.tscn|Map.tscn]]
- [[02_godot_project/ip---imperio-patrimonial/scenes/map/LandPlot.tscn|LandPlot.tscn]]
- [[02_godot_project/ip---imperio-patrimonial/scenes/ui/layout/map_mode_selector.tscn|map_mode_selector.tscn]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/layout/map_mode_selector.gd|map_mode_selector.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/main/main.gd|main.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]

## Organização bairro/quadra

O desdobramento visual do mapa segue o submódulo [[docs/submodulos/mapa/13_organizacao_bairros_quadras|3.13 — Organização de Bairros e Quadras]].

Regra vigente:

- bairro é a unidade territorial principal;
- quadra é unidade visual/intermediária;
- lote é unidade jogável;
- a quadra visual não substitui lote, UPT nem domínio econômico;
- ruas devem separar blocos de lotes e garantir acesso visual a todos os blocos jogáveis;
- construções devem respeitar recuo visual para manter rua e calçada legíveis;
- não criar um submódulo para cada bairro como padrão;
- dados por bairro ficam em CSV/JSON;
- fichas específicas de bairro só devem existir como apoio quando houver necessidade real;
- `GameState` não deve receber lógica de quadra, estética ou LOD.

## Processadores e sistemas conectados

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/population_system.gd|population_system.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[02_godot_project/ip---imperio-patrimonial/data/balance/upt.csv|Godot — upt.csv]]
- [[02_godot_project/ip---imperio-patrimonial/data/balance/property_types.csv|Godot — property_types.csv]]
- [[02_godot_project/ip---imperio-patrimonial/data/balance/neighborhoods.csv|Godot — neighborhoods.csv]]
- [[02_godot_project/ip---imperio-patrimonial/data/balance/region_adjacency.csv|Godot — region_adjacency.csv]]
- [[02_godot_project/ip---imperio-patrimonial/data/balance/region_unlock_rules.csv|Godot — region_unlock_rules.csv]]
- [[02_godot_project/ip---imperio-patrimonial/data/balance/road_infrastructure.csv|Godot — road_infrastructure.csv]]
- [[data/balance/upt.csv|upt.csv]]
- [[data/balance/property_types.csv|property_types.csv]]
- [[data/balance/neighborhoods.csv|neighborhoods.csv]]
- [[data/balance/region_adjacency.csv|region_adjacency.csv]]
- [[data/balance/region_unlock_rules.csv|region_unlock_rules.csv]]
- [[data/balance/road_infrastructure.csv|road_infrastructure.csv]]

## Função dos dados

| Arquivo | Função |
|---|---|
| `upt.csv` | Define tipos de lote e capacidade UPT |
| `property_types.csv` | Define custo UPT de imóveis/construções |
| `neighborhoods.csv` | Define bairros, classes, vocações, zonas, demanda e fator turístico |
| `region_adjacency.csv` | Define conexões planejadas entre bairros e tipo de bloqueio territorial |
| `region_unlock_rules.csv` | Define requisitos/projetos para liberar o próximo bairro em fatias de UPT |
| `road_infrastructure.csv` | Define acesso viário, qualidade de ruas, acesso principal, tipo de via e fator logístico por bairro |

---

# Regra UPT v0.3

UPT significa **Unidade de Parcela Territorial**.

É uma métrica abstrata de ocupação do mapa, não uma área física em metros quadrados.

## Referência do mapa completo

| Indicador | Valor |
|---|---:|
| Capacidade territorial total | 11.000 UPT |
| Território econômico/jogável | 70% a 78% |
| Infraestrutura, vias, parques, rios, pontes, órgãos e áreas técnicas | 22% a 30% |
| Lotes jogáveis estimados | 1.900 a 2.000 |
| Construções econômicas ativas no late game | 1.250 a 1.590 |

## Fórmula

```text
percentual_do_mapa = UPT_ocupada / 11000 * 100
```

## Exemplo

```text
10 UPT / 11000 = 0,0909% do mapa completo
```

A referência anterior de 6.000 UPT fica preservada apenas como histórico. A escala ativa do Módulo 3 é `11.000 UPT`, distribuída de forma assimétrica entre os 22 bairros por vocação, preço, classe, infraestrutura e papel estratégico. A densidade ativa é v0.3: bairros comuns ficam em torno de 70 a 100 lotes, e bairros estratégicos progridem acima disso. A tabela operacional fica em `data/balance/region_upt_distribution.csv`.

## Distribuição UPT v0.3 por bairro

| Bairro | Papel | UPT total | Lotes jogáveis | Construções finais esperadas |
|---|---|---:|---:|---:|
| Porto Azul | Porto/logística | 620 | 110 | 68-85 |
| Nova Redinha | Residencial inicial | 360 | 75 | 45-60 |
| Dunas do Sol | Ambiental/turística | 420 | 65 | 38-50 |
| Jardim Potengi | Residencial médio | 440 | 85 | 55-68 |
| Mar Serena | Turística/praia | 530 | 95 | 62-78 |
| Mirante Azul | Alta valorização | 480 | 90 | 58-72 |
| Vale Verde | Verde/residencial | 430 | 75 | 45-60 |
| Rio Claro | Fluvial/conexão | 480 | 85 | 55-68 |
| Lagoa Clara | Lazer/turismo leve | 500 | 90 | 58-72 |
| Alto do Farol | Institucional/turístico | 580 | 105 | 68-84 |
| Centro Imperial | Centro principal | 820 | 150 | 95-120 |
| Jardim das Palmeiras | Bairro inicial | 360 | 75 | 45-60 |
| Bela Enseada | Turística/residencial | 510 | 95 | 62-78 |
| Costa Clara | Costeiro médio | 470 | 90 | 58-72 |
| Praia Bela | Premium/turística | 600 | 110 | 70-88 |
| Vila Atlântica | Turística/residencial | 540 | 95 | 62-78 |
| Morada do Vento | Expansão residencial | 430 | 75 | 45-60 |
| Parque dos Coqueiros | Verde/residencial | 460 | 70 | 40-55 |
| Ponta Dourada | Premium/estratégico | 660 | 125 | 78-100 |
| Nova Esperança | Popular/expansão | 380 | 80 | 50-64 |
| Recanto das Pontes | Conexão/infraestrutura | 480 | 85 | 55-68 |
| Distrito das Dunas | Ambiental/futuro | 450 | 65 | 38-50 |
| **Total** |  | **11.000** | **1.990** | **1.250-1.590** |

Regra de início: o primeiro bairro liberado continua sendo o bairro mais barato pelo critério de balanceamento vigente. A distribuição acima define escala territorial; ela não substitui a regra de seleção inicial.

---

# Tipos de lote

Fonte:

- [[02_godot_project/ip---imperio-patrimonial/data/balance/upt.csv|Godot — upt.csv]]

| Tipo | Capacidade | Uso inicial |
|---|---:|---|
| Lote Micro | 1 UPT | Kitnet, casa simples, loja pequena ou sala comercial |
| Lote Pequeno | 2 UPT | Casa média ou apartamento médio |
| Lote Médio | 4 UPT | Apartamento premium ou mercado de bairro |
| Lote Grande | 8 UPT | Pousada simples e ativos médios |
| Lote Estratégico | 12 UPT | Hotel pequeno e ativos raros |

---

# UPT por imóvel

Fonte:

- [[02_godot_project/ip---imperio-patrimonial/data/balance/property_types.csv|Godot — property_types.csv]]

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

---

# Regra de construção

Uma construção só pode entrar em um lote se:

```text
upt_cost_do_imovel <= upt_capacity_do_lote
```

Essa regra impede que um imóvel maior seja construído em um lote sem capacidade territorial suficiente.

Exemplos:

| Lote | Capacidade | Construção | UPT necessária | Resultado |
|---|---:|---|---:|---|
| Micro | 1 | Kitnet Simples | 1 | Permitido |
| Micro | 1 | Casa Média | 2 | Bloqueado |
| Pequeno | 2 | Casa Média | 2 | Permitido |
| Médio | 4 | Mercado de Bairro | 4 | Permitido |
| Grande | 8 | Hotel Pequeno | 12 | Bloqueado |
| Estratégico | 12 | Hotel Pequeno | 12 | Permitido |

---

# Bairros e regiões

Fonte:

- [[02_godot_project/ip---imperio-patrimonial/data/balance/neighborhoods.csv|Godot — neighborhoods.csv]]

O arquivo `neighborhoods.csv` contém bairros/regiões fictícias com:

- `neighborhood_id`;
- nome;
- classe;
- vocação;
- zona;
- demanda;
- fator turístico.

A lista oficial segue referência visual inspirada em uma cidade litorânea brasileira, com regiões como:

- Porto Azul;
- Nova Redinha;
- Dunas do Sol;
- Jardim Potengi;
- Mar Serena;
- Mirante Azul;
- Vale Verde;
- Rio Claro;
- Lagoa Clara;
- Alto do Farol;
- Centro Imperial;
- Jardim das Palmeiras;
- Bela Enseada.

A fonte canônica da lista completa é o CSV.

---

# Classe de localização

A classe de localização representa a atratividade geral do bairro/lote.

Ela pode afetar:

- preço do terreno;
- potencial de renda;
- interesse de NPCs;
- reputação do ativo;
- demanda;
- desbloqueio;
- elegibilidade para leilões;
- exigência institucional;
- potencial turístico.

Classes esperadas:

- S;
- A;
- B;
- C;
- D.

Quanto maior a classe, maior tende a ser:

- valor de mercado;
- procura;
- exigência de reputação;
- competitividade nos leilões;
- interesse de NPCs.

Relacionado:

- [[docs/submodulos/mapa/05_classe_localizacao|3.5 — Classe de localização]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]

---

# Vocação regional

A vocação regional define o tipo de uso mais adequado para uma área.

Exemplos de vocação:

- residencial;
- comercial;
- turística;
- industrial leve;
- institucional;
- infraestrutura;
- mista;
- premium;
- popular.

A vocação pode afetar:

- renda de ativos;
- escolha de construção;
- decisão de NPC;
- preço;
- demanda;
- turismo;
- sucesso de negócios;
- maturidade;
- Gazeta;
- eventos regionais.

Relacionado:

- [[docs/submodulos/mapa/04_vocacao_regional|3.4 — Vocação regional]]
- [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação Regional e Localização]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]

---

# Áreas bloqueadas e desbloqueáveis

O mapa começa com uma parte limitada dos lotes disponíveis.

Regra consolidada: a expansão territorial é **bairro por bairro**.

O mapa completo pode representar a cidade inteira e futuras expansões, mas a disponibilidade econômica avança por bairros/regiões individuais. O jogo não deve liberar uma macroparte inteira do mapa de uma vez; cada bairro tem seu próprio estado de bloqueio, prévia, liberação parcial, liberação gradual e maturação.

Regra operacional de liberação: cada rodada libera aproximadamente `25%` da área/UPT total do bairro, começando por setores compactos de quadra e, dentro deles, pelos lotes de menor classe/preço. Se um lote individual ultrapassar a meta de 25%, ele ainda pode ser liberado para garantir avanço mínimo.

No estado atual:

- o mapa começa pelo bairro mais barato (`Nova Esperança`) com a primeira fatia de `25%` da UPT liberada;
- os demais começam bloqueados;
- áreas bloqueadas podem liberar lotes gradualmente por bairro/região;
- a liberação prioriza quadras/setores compactos e depois terrenos mais baratos/ruins;
- manifestação de interesse em lote bloqueado já verifica reputação institucional mínima conforme classe do lote.

## Regra futura

Áreas bloqueadas podem depender de:

- nível do jogador;
- reputação institucional;
- patrimônio;
- Gazeta;
- eventos públicos;
- concessões;
- crescimento urbano;
- população;
- infraestrutura;
- projetos do Império;
- disputa política/institucional;
- desbloqueio por região.

Quando um bairro desbloqueia, o Império ainda não coloca todos os lotes em mercado. A regra padrão é abrir uma fatia de 25% da UPT do bairro e deixar terrenos melhores para convocação por interesse, reputação, títulos, leilões, concessões ou eventos.

Relacionado:

- [[docs/submodulos/mapa/06_areas_bloqueadas|3.6 — Áreas bloqueadas e desbloqueáveis]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]

---

# Mapa visual

O mapa visual atual é protótipo funcional.

Referências visuais oficiais:

- `333.png`, na raiz do projeto, orienta o mapa jogável: cidade costeira com bairros nomeados, ruas e avenidas claras, zonas por vocação, costa, rio, porto, centro, turismo, áreas verdes e ativos estratégicos.
- `111.png`, na raiz do projeto, orienta a macrovisão de expansão territorial: cidade em partes, infraestrutura de larga escala, legenda, continuidade do império e ativos estratégicos.

Essas imagens são referência de composição e linguagem visual. O Módulo 3 continua responsável por dados e regras territoriais; o Módulo 22B aplica acabamento, ambientação e fluxo urbano.

Estado atual:

- grade visual 50x40;
- lotes clicáveis;
- cena base `Map.tscn`;
- cena base `LandPlot.tscn`;
- informações territoriais exibidas no painel de lote;
- modo visual padrão `ownership`, com preenchimento por propriedade/status;
- azul para lote do jogador, cor do NPC para lote de concorrente, cinza para disponível, escuro para bloqueado, laranja para leilão e amarelo para obra;
- modos visuais iniciais via API: `ownership`, `vocation`, `class`, `upt` e `activity`;
- faixa visual por classe aparece somente no modo `class`;
- barra visual de ocupação UPT aparece somente no modo `upt`;
- guias territoriais iniciais de costa, rio, porto e aeroporto;
- camada `StrategicLandmarks` para marcos visuais simples de porto, centro, lagoa, instituição/farol, parque, turismo, transporte e órgãos do Governo Imperial;
- `StrategicLandmarks` lê `map.strategic_landmark_projects` para desenhar cada marco como planejado, canteiro de obra institucional ou marco concluído;
- marcos estratégicos não governamentais são clicáveis e abrem `StrategicLandmarkDetailDialog`, com leitura territorial do que o bloco representa e como ele deve evoluir no mapa;
- atualização visual por eventos de compra, construção, leilão e mudança de estado;
- `MapGenerator` como coordenador visual: materiais, composição de camadas, eventos e LOD;
- builders visuais especializados para evitar concentração de lógica no mapa: `RoadLayerBuilder` para ruas/avenidas/calçadas, `QuadraLayerBuilder` para quadras/esquinas/miolos visuais, `NeighborhoodSectorLayerBuilder` para setores do bairro focado, `NeighborhoodContextLayerBuilder` para rótulo/contexto do bairro atual, `RegionCoverBuilder` para cobertura congelada de bairros e `StrategicLandmarkLayerBuilder` para marcos estratégicos/cívicos/governamentais;
- sem legenda fixa no runtime enquanto as cores não tiverem correspondência inequívoca com o mapa;
- expansão visual futura planejada para bairros, zonas, filtros/legenda e infraestrutura completa.
- plano operacional deve aproximar a leitura do mapa de `333.png` sem abandonar a regra de liberação bairro por bairro.

## Regra

O visual do mapa deve representar o estado territorial do jogo.

Estados esperados:

- público;
- privado;
- bloqueado;
- em leilão;
- comprado;
- em construção;
- construído;
- abandonado;
- valorizado;
- degradado;
- turístico;
- estratégico.

Relacionado:

- [[docs/submodulos/mapa/10_mapa_visual|3.10 — Mapa visual]]
- [[docs/submodulos/mapa/plano_implementacao_mapa_visual|Plano de Implementação — Mapa Visual]]
- [[docs/modulos/estados_visuais|Módulo 5 — Estados Visuais dos Ativos]]
- [[docs/regras/regras_estados_visuais|Regras de Estados Visuais]]

---

# Itens territoriais de apoio

Transportes e logística territorial não aparecem como submódulo explícito na lista principal do Documento Mestre.

No projeto, eles ficam documentados como apoio em:

- [[docs/submodulos/mapa/apoio_transportes_logistica|Apoio — Transportes e Logística]]

Eles influenciam:

- mapa;
- turismo;
- utilidades;
- negócios;
- vocação regional;
- valorização;
- acesso;
- capacidade urbana.

---

# Integrações principais

| Módulo | Integração com o mapa |
|---|---|
| [[docs/modulos/nucleo|Módulo 1 — Núcleo]] | Avanço de tempo, save/load, eventos globais |
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Dono dos lotes, ativos e patrimônio |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Construção, imóveis, lotes e estados físicos |
| [[docs/modulos/estados_visuais|Módulo 5 — Estados Visuais]] | Representação visual de ativos |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Demanda regional e renda |
| [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação e Localização]] | Adequação entre região e tipo de ativo |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Construções possíveis e receitas |
| [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]] | Fator turístico, praia, hotéis e sazonalidade futura |
| [[docs/modulos/utilidades|Módulo 10 — Utilidades]] | Infraestrutura regional e concessões futuras |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Garantias, financiamento e valor patrimonial |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Leilões de terrenos públicos e ativos |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Escolha de lotes, construção e disputa territorial |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Desbloqueio, reputação institucional e restrições |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias regionais, obras e leilões |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas de lote, construção, leilão e desbloqueio |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Painel de lote, HUD territorial e visual do mapa |

---

# Eventos esperados

Eventos atuais ou esperados relacionados ao mapa:

- `lot_purchased`;
- `construction_started`;
- `construction_progress_updated`;
- `building_constructed`;
- `lot_visual_state_changed`;
- `public_land_auction_started`;
- `auction_bid_placed`;
- `auction_finalized`;
- `regional_population_updated`;
- `asset_revenues_recalculated`;
- `strategic_landmark_project_started`;
- `strategic_landmark_progress_updated`;
- `strategic_landmark_completed`.

Eventos futuros:

- `region_unlocked`;
- `locked_lot_interest_registered`;
- `neighborhood_value_changed`;
- `regional_vocation_changed`;
- `regional_infrastructure_updated`;
- `upt_usage_updated`;
- `tourism_capacity_updated`;
- `residential_capacity_updated`.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Regras de preço territorial

O preço do terreno deve considerar:

- classe do bairro;
- demanda regional;
- vocação;
- UPT;
- tipo de lote;
- fator turístico;
- zona;
- desbloqueio;
- interesse de NPCs;
- potencial de construção;
- escassez territorial.

Estado atual:

- o preço do terreno já passou a ser calculado por bairro, classe, demanda e UPT.

Relacionado:

- [[docs/regras/regras_precificacao|Regras de Precificação]]

---

# Feito nesta rodada de documentação

- Submódulos do Módulo 3 revisados e ampliados.
- Criado índice próprio em [[docs/submodulos/mapa/_index|Submódulos — Módulo 3]].
- Documentadas as fontes de dados usadas por regiões, lotes, UPT, vocação, classe e capacidades.
- Registrado com clareza o que já existe no Godot e o que ainda é apenas dado/documentação.
- Corrigida a árvore de módulos para separar:
  - capacidade residencial;
  - capacidade turística.

---

# Feito nesta rodada de código

- `GameState` permanece como orquestrador fino e fachada pública para outros módulos.
- `MapState` passou a concentrar as regras territoriais do Módulo 3.
- `GameState` carrega `neighborhoods.csv`, `upt.csv` e delega a criação/consulta de lotes para `MapState`.
- `MapState.create_lot_config()` gera configuração territorial por lote.
- Cada lote passa a receber:
  - `neighborhood_id`;
  - nome do bairro;
  - classe;
  - vocação;
  - zona;
  - demanda;
  - fator turístico;
  - tipo de lote.
- O preço do terreno passou a ser calculado por bairro, classe, demanda e UPT.
- O mapa começa pelo bairro mais barato (`Nova Esperança`) com a primeira fatia de `25%` da UPT liberada; os demais bairros/lotes permanecem bloqueados.
- No protótipo 50x40, os bairros ocupam blocos contíguos na ordem de acesso, ponderados por `playable_lots` da densidade v0.3, em vez de ficarem espalhados pela grade ou comprimidos em poucos quadrados. Isso permite enxergar a progressão bairro por bairro já na interface.
- O primeiro bloco continua sendo o bairro mais barato (`Nova Esperança`), mas a abertura inicial agora usa 25% da UPT em setores compactos de 4x4 para parecer loteamento/quadra.
- O estado dos lotes passa a ser salvo em `map.lots`.
- O painel de lote mostra:
  - bairro;
  - classe;
  - vocação;
  - zona;
  - dono;
  - tipo.
- O mapa ganhou resumo UPT por mapa e por região.
- O HUD ganhou o modo visual `Bairro`, que pinta cada bairro com uma cor própria e mantém marcadores de classe/status no lote.
- Áreas bloqueadas podem liberar lotes gradualmente por bairro/região, abrindo 25% da UPT do bairro por vez e escolhendo primeiro setores compactos, depois os terrenos mais baratos/ruins.
- Manifestação de interesse em lote bloqueado já verifica reputação institucional mínima conforme classe do lote.
- Resumos UPT por mapa/região, preço territorial, seleção de bairro/tipo de lote, desbloqueio e manifestação de interesse ficam fora do `GameState` e dentro do domínio do mapa.
- `map_generator.gd` cria guias territoriais iniciais: costa, rio, porto e aeroporto.
- `map_generator.gd` mantém `current_visual_mode` e repassa o modo para todos os lotes.
- `lot.gd` desenha o modo padrão por propriedade/status e alterna camadas de classe/UPT apenas nos modos específicos.
- O visual do mapa reage a eventos de compra, construção, leilão e mudança de estado visual.

---

# Pendências principais

- Integrar manifestação de interesse com UI.
- Integrar manifestação de interesse com notificações.
- Integrar manifestação de interesse com futuro leilão público.
- Persistir histórico de desbloqueios.
- Persistir histórico de interesses em lotes bloqueados.
- Persistir estado de liberação por bairro/região.
- Integrar infraestrutura regional ao valor.
- Integrar infraestrutura regional à renda.
- Integrar infraestrutura regional à demanda.
- Integrar infraestrutura regional ao turismo.
- Melhorar representação visual de bairros.
- Criar legenda/filtros clicáveis de classe, vocação, status, dono e UPT apenas quando a leitura visual estiver coerente no mapa.
- Implementar controle de modo visual conforme [[docs/submodulos/mapa/plano_implementacao_mapa_visual|Plano de Implementação — Mapa Visual]].
- Refinar representação visual de bairros, zonas e regiões.
- Refinar materiais e leitura visual de classes, vocações e bloqueios.
- Criar relatórios visuais de UPT por região.
- Criar painel territorial mais completo.
- Criar filtros de mapa por:
  - dono;
  - classe;
  - vocação;
  - preço;
  - status;
  - região;
  - UPT;
  - potencial turístico.
- Evoluir a grade visual 50x40 para bairros com contornos mais orgânicos e melhor composição urbana.
- Integrar estados visuais avançados.
- Criar testes específicos para geração de mapa, UPT e desbloqueios.

---

# Critério de conclusão

O Módulo 3 será considerado completo quando:

- regiões e bairros estiverem estruturados em dados;
- lotes carregarem todos os metadados territoriais relevantes;
- UPT total, ocupada e disponível forem calculadas de forma confiável;
- vocação regional influenciar construção, renda, turismo e decisões de NPCs;
- classe de localização influenciar preço, demanda e leilões;
- áreas bloqueadas forem liberadas por regras claras;
- infraestrutura regional influenciar valor e demanda;
- capacidade residencial for usada por população;
- capacidade turística for usada por turismo;
- mapa visual representar estados reais dos lotes;
- save/load preservar estado territorial completo;
- UI permitir leitura clara do território;
- testes cobrirem geração, UPT, lote, desbloqueio, preço e persistência.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd|test_ui_panels.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

Cobertura esperada:

- carregamento de `upt.csv`;
- carregamento de `property_types.csv`;
- carregamento de `neighborhoods.csv`;
- geração de lote;
- atribuição de bairro;
- atribuição de classe;
- atribuição de vocação;
- cálculo de preço;
- cálculo de UPT;
- validação `upt_cost <= upt_capacity`;
- status de lote;
- desbloqueio de lote;
- save/load de `map.lots`;
- painel de lote.
- camadas visuais de classe, vocação, status, UPT e dono;
- guias territoriais de costa, rio, porto e aeroporto.

---

# Status geral

| Área | Status |
|---|---|
| Mapa 3D em grade visual 50x40 | Implementado/protótipo |
| Lotes clicáveis | Implementado |
| `lot_id` | Implementado |
| Preço de lote | Parcial funcional |
| Status de lote | Implementado |
| Dono do lote | Implementado |
| Bairro/região | Parcial funcional |
| Classe de localização | Parcial funcional |
| Vocação regional | Parcial funcional |
| Zona | Parcial funcional |
| Tipo de lote | Implementado |
| UPT total do lote | Implementado |
| UPT ocupada | Parcial funcional |
| Regra `upt_cost <= upt_capacity` | Implementado |
| `upt.csv` | Implementado |
| `property_types.csv` | Implementado |
| `neighborhoods.csv` | Implementado |
| 22 bairros/regiões fictícias | Parcial funcional |
| Painel de lote com dados territoriais | Parcial funcional |
| Áreas bloqueadas | Parcial funcional |
| Liberação gradual de lotes | Parcial funcional |
| Manifestação de interesse | Parcial funcional |
| Reputação mínima para interesse | Parcial funcional |
| Resumo UPT por mapa/região | Parcial funcional |
| Infraestrutura regional | Pendente/parcial |
| Capacidade residencial | Parcial documental |
| Capacidade turística | Parcial documental |
| Mapa visual avançado | Parcial funcional |
| Modos visuais do mapa | Parcial funcional |
| Legenda do mapa | Pendente |
| Relatórios territoriais | Pendente |
| Testes específicos de mapa | Parcial funcional |

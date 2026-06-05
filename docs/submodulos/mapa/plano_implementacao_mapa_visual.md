# Plano de Implementação — Mapa Visual

Documento operacional do Módulo 3 — Mapa, Regiões e UPT.

Relacionado:

- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/submodulos/mapa/10_mapa_visual|3.10 — Mapa visual]]
- [[docs/submodulos/mapa/12_sistema_navegacao_mapa|3.12 — Sistema de Navegação do Mapa]]
- [[docs/submodulos/mapa/13_organizacao_bairros_quadras|3.13 — Organização de Bairros e Quadras]]
- [[docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial|Guia — Refinamento visual do bairro inicial]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

## Objetivo

Transformar o mapa visual em uma leitura territorial clara, sem sobrepor todas as informações ao mesmo tempo. A grade operacional atual é 50x40, com 2.000 células/lotes visuais para aproximar os 1.990 lotes jogáveis previstos na régua de densidade v0.3.

A distribuição territorial ativa usa bairros em blocos retangulares/bandas compactas. O bairro não deve ser uma faixa linear comprida: a leitura precisa favorecer expansão em área, quadras reconhecíveis e liberação de 25% como recorte dentro do bairro.

O mapa deve ter um modo padrão simples para jogar e modos/filtros separados para análises específicas.

Paleta oficial:

- UI e painéis: `Ink + Gold + Parchment`, centralizada em `scripts/ui/core/ui_style.gd`;
- mapa/cidade: verde urbano, areia, azul litoral, cinza asfalto e estados funcionais, centralizados em `scripts/map/map_visual_palette.gd`;
- ouro no mapa é acento de seleção/oportunidade, não preenchimento dominante.

---

## Referências visuais oficiais

As imagens abaixo ficam registradas como referências visuais oficiais do mapa enquanto estiverem na raiz do projeto:

- `333.png` — referência principal do **mapa jogável**: cidade litorânea com bairros nomeados, zonas por vocação, ruas/avenidas legíveis, áreas estratégicas, costa, rio, porto, centro e bairros verdes/turísticos.
- `111.png` — referência de **cidade expandida / macrovisão territorial**: continuidade do império, expansão por partes, painel lateral de legenda, ativos estratégicos e infraestrutura de grande escala.

Essas imagens não definem regra econômica. Elas orientam composição, hierarquia visual, leitura territorial e ambientação. As regras continuam vindo dos dados e processadores do Módulo 3.

Checklist técnico derivado das referências:

- bairros devem ser visualmente identificáveis como áreas, não apenas nomes sobre uma grade;
- cada bairro precisa sugerir vocação: residencial, comercial, turística, institucional, logística, verde/ambiental ou estratégica;
- ruas locais devem formar quadras; avenidas devem separar bairros e criar eixos de expansão;
- costa, rio, porto, pontes/acessos e áreas institucionais devem existir como elementos territoriais reconhecíveis;
- labels de bairro devem ser seletivos: bairro atual, bairro focado e próximos 2 ou 3 alvos de expansão, não todos ao mesmo tempo;
- legenda/filtros devem explicar apenas o modo visual ativo, evitando legenda fixa desconectada das cores reais do mapa;
- ativos estratégicos devem aparecer como marcos visuais quando desbloqueados ou em prévia: porto, energia/saneamento, instituição, transporte, parque/natureza;
- expansão deve continuar bairro por bairro, com liberação interna de cerca de 25% por rodada, mesmo que a imagem de referência mostre a cidade inteira.

Integração com 22B:

- Módulo 3 define domínio territorial, UPT, lotes, bairros, ruas funcionais e desbloqueio;
- Módulo 22B transforma esses dados em aparência urbana, ambientação, detalhes, marcos, vegetação, fluxo visual e acabamento;
- `GameState` permanece orquestrador/fachada fina e não deve receber regra visual.

---

## Princípio de design

O mapa não deve tentar mostrar propriedade, vocação, classe, status, UPT e dono simultaneamente.

Cada modo visual deve responder a uma pergunta:

- Quem controla este lote?
- Em qual bairro/região este lote está e qual parte da cidade está sendo aberta?
- Qual é a vocação desta área?
- Qual é a classe de localização?
- Quanto de UPT está ocupado?
- Onde há obras, leilões ou bloqueios?

Além de leitura visual, o mapa deve permitir navegação operacional. O jogador precisa mover a câmera, aproximar, girar e focar lotes sem depender apenas da visão inicial fixa.

Referência territorial:

- mapas visuais em partes representam a cidade completa e sua expansão futura;
- a liberação jogável acontece bairro por bairro;
- bairros bloqueados podem aparecer como prévia visual, mas não entram no mercado até regra de desbloqueio;
- um bairro desbloqueado deve liberar cerca de `25%` da área/UPT por vez, começando por lotes piores e mais baratos, mantendo disputa, escassez e leilões.
- vias são infraestrutura funcional antes de serem acabamento estético: ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária devem existir no mapa para dar leitura territorial aos desbloqueios.

---

## Plano de 6 passos

### 1. Visual padrão por propriedade/status

Status: **implementado inicial**.

O modo padrão do mapa é `ownership`.

Regra visual:

- preenchimento azul: lote do jogador;
- preenchimento na cor do NPC: lote de NPC;
- preenchimento cinza: lote disponível;
- preenchimento escuro: lote bloqueado;
- preenchimento laranja: lote em leilão;
- preenchimento amarelo: obra em andamento;
- seleção: destaque azul forte no lote selecionado.

Nesse modo, faixas de classe, barra UPT e marcador de dono não aparecem. O objetivo é reduzir ruído.

Refinamento atual:

- prédios concluídos usam volumes procedurais simples por categoria do catálogo: residencial, comercial, turismo, logística e institucional;
- a paleta do prédio usa a categoria de `property_types.csv` antes de aplicar estado visual/dono;
- obras comunicam progresso por altura e detalhes discretos.

### 2. Modos de visualização separados

Status: **implementado inicial, com expansão territorial em refinamento**.

Modos planejados:

- `ownership` — propriedade/status;
- `region` — bairro/região e estágio de liberação territorial;
- `vocation` — vocação regional;
- `class` — classe S/A/B/C/D;
- `upt` — ocupação territorial;
- `activity` — obras, leilões, bloqueios e estados especiais.
- `expansion` — estágio de liberação territorial por bairro.

O mapa já expõe `set_visual_mode(mode)` e cada lote expõe `set_visual_mode(mode, is_selected)`.

O modo ativo altera o preenchimento e os marcadores dos lotes, em vez de depender de legenda fixa sem relação operacional com o mapa.

No modo `expansion`, o mapa já diferencia:

- `blocked` — bairro bloqueado, sem lote jogável aberto;
- `preview` — bairro vizinho visível como prévia territorial, mas ainda sem projeto liberado;
- `partial` — bairro parcialmente liberado, ainda com lotes bloqueados;
- `mature` — bairro com maturidade territorial suficiente para destravar novos projetos;
- `project_source` — bairro de origem que permite iniciar expansão;
- `project_available` — bairro alvo com projeto disponível;
- `project_active` — bairro alvo com projeto em andamento;
- `unlocked` — bairro já desbloqueado por projeto concluído.

### 3. Controle de modo do mapa

Status: **implementado inicial**.

Controle de UI criado no HUD para alternar:

```text
Propriedade | Bairro | Obras | Gestão
```

Esse controle altera o mapa ou abre uma ação operacional frequente, não apenas explica cores. Filtros técnicos como Vocação, Classe, UPT e Expansão continuam suportados por API para análises futuras, mas não ficam na barra principal do jogador.

Não deve haver legenda fixa até que as cores do modo ativo sejam inequívocas.

Arquivos ativos:

- `scenes/ui/layout/map_mode_selector.tscn`
- `scripts/ui/layout/map_mode_selector.gd`
- `scripts/main/main.gd`

### 3.1. Navegação do jogador no mapa

Status: **implementado inicial**.

Controles ativos:

- clique esquerdo: seleciona lote;
- botão do meio do mouse + arrastar: move/pan no mapa;
- botão direito + arrastar: gira a câmera;
- roda do mouse: aproxima/afasta;
- `W/A/S/D` ou setas: move/pan no mapa;
- `Q/E`: gira a câmera;
- `F`: foca o lote selecionado;
- `I`: entra em inspeção próxima do lote selecionado;
- `Home`: volta o foco para o centro do mapa.
- botão `Ver` no painel regional: foca o bairro selecionado e ativa o modo `region`.
- início do jogo: a câmera foca automaticamente o bairro inicial jogável (`Nova Esperança`) em vez do centro global do mapa.

O objetivo é sair da contemplação fixa e permitir que o mapa seja usado como instrumento de decisão.

Modos de navegação ativos:

- `strategic`: visão padrão de cidade e leitura territorial;
- `neighborhood_inspection`: foco em bairro, usado pelo botão `Ver` e por fluxos de análise regional;
- `street_inspection`: inspeção próxima de lote/construção, ativada por zoom forte, `F` ou `I`.

Regra de produto: o modo de inspeção próxima atual permite aproximar da construção e ler o lote, mas ainda não é navegação dentro das ruas. A navegação estilo rua, com câmera presa à malha viária, colisão simplificada e leitura de frente de quadra, fica como evolução posterior do Submódulo 3.12.

Arquivos ativos:

- `scripts/main/main.gd`
- `scripts/map/map_generator.gd`
- `scripts/ui/regional_info_panel.gd`
- `scripts/core/event_catalog.gd`
- `tests/test_ui_manager_22a.gd`
- `tests/test_ui_panels.gd`

### 3.2. Malha viária básica

Status: **implementado inicial**.

O mapa agora possui a camada procedural `RoadLayer`.

Escopo ativo:

- ruas locais entre blocos de lotes, desenhadas apenas nos bairros detalhados/liberados/focados;
- ruas locais do bairro detalhado alternam espaçamento visual 2/3 por bairro/eixo para quebrar a grade rígida sem persistir rua por lote;
- avenidas principais separando eixos maiores;
- rotas especiais entre bairros: via portuária, estrada costeira, ponte/acesso e corredor logístico;
- ruas como `MeshInstance3D` sem colisão, portanto não competem com clique/seleção de lote;
- dados viários por bairro em `data/balance/road_infrastructure.csv`;
- campos propagados para lotes: `road_access`, `street_quality`, `main_access`, `local_road_type`, `main_road_type`, `unlock_road_type` e `logistics_access`;
- fatores derivados em `MapState`: `road_value_factor`, `road_demand_factor` e `logistics_access_factor`.

Regra de implementação:

- `GameState` apenas carrega e expõe os dados como fachada fina;
- `MapState` calcula fatores territoriais;
- `MapGenerator` desenha a camada visual;
- desbloqueios continuam bairro por bairro e liberam cerca de `25%` da UPT do bairro alvo.

Próximo refinamento: fazer projetos ativos desenharem obra viária mais explícita antes da liberação do bairro alvo.

### 3.3. Quadras e LOD por zoom

Status: **implementado inicial**.

O mapa agora possui a camada procedural `QuadraLayer`.

Regra visual:

- cada quadrado pequeno continua sendo um lote jogável;
- a quadra é uma leitura visual agrupada, alternando blocos 2x2, 3x2 e 2x3 quando o recorte permanece dentro do mesmo bairro;
- `QuadraLayer` não cria domínio econômico novo e não altera UPT, compra, construção ou desbloqueio;
- `GameState` não participa dessa camada, mantendo-se como orquestrador/fachada fina;
- `MapGenerator` controla a leitura visual e `Lot` apenas obedece o nível de detalhe.
- `Lot` mantém footprint reduzido em construções simples e recuo em construções anexadas para preservar rua e calçada.
- `Lot` cria portas, janelas, vitrines e faixa de acesso/calçada interna em fachadas residenciais/comerciais.
- A frente visual do lote/conjunto é calculada em `Lot.gd` por `_get_primary_facade_side()` -> `_get_frontage_side_for_bounds()`, usando bounds de lote/anexos e os mesmos limites locais 2/3 de `RoadLayerBuilder`, com recuo aplicado por `_get_frontage_setback_offset()`. O fallback 2x2 só vale se o lote não tiver dados de bairro.
- Se no futuro o mapa passar a persistir acesso viário por lote, essa escolha de frente pode ser refinada com dados de rua local, avenida, rua perimetral ou calçada interna; hoje a fachada básica já está alinhada à malha viária local.
- `NeighborhoodSectorLayer` divide o bairro focado com cortes assimétricos, não mais por quatro quadrantes exatamente iguais, e adiciona marcadores de canto para suavizar o retângulo dos setores.

LOD ativo por distância de câmera:

- `far`: leitura de cidade/quadras, escondendo malha individual dos lotes e ruas locais finas;
- `medium`: quadras, lotes e ruas locais;
- `near`: lote/construção, com marcadores do modo ativo como UPT, classe e atividade.

Integração:

- `Main` informa a distância de câmera ao mapa por `set_camera_distance()`;
- `MapGenerator` converte distância em `far`, `medium` ou `near`;
- `Lot` esconde ou exibe malha, prédio e marcadores conforme o detalhe.

Próximo refinamento: conectar projetos viários a trechos visuais em obra e evoluir a composição para contornos/áreas ainda mais orgânicas quando houver assets ou regras do 22B.

### 3.4. Cobertura de bairros bloqueados

Status: **implementado com streaming inicial por bairro**.

Regra operacional:

- bairro sem lote liberado não precisa renderizar cada lote em detalhe;
- lotes bloqueados permanecem nos dados e podem ser liberados por regra territorial, mas ficam fora da renderização detalhada;
- bairros totalmente bloqueados aparecem como cobertura simples em `RegionCovers`;
- quando o bairro recebe liberação territorial, o rebuild amplo de região remove a cobertura e mostra os lotes liberados;
- eventos pontuais em bairro já aberto continuam usando atualização incremental por `lot_id`.
- a inicialização do mapa cria nós 3D detalhados apenas para lotes não bloqueados;
- bairros bloqueados usam bounds calculados pelo estado do mapa, não pelos nós renderizados;
- ao focar um bairro, `MapGenerator.set_focused_region(region_id)` cria o chunk detalhado daquele bairro;
- se um evento pontual liberar/comprar/construir em um lote ainda sem nó, o mapa cria o nó daquele lote sob demanda.
- a câmera inicial foca o bairro inicial e força criação do chunk detalhado do primeiro bairro jogável.

Essa etapa reduz ruído visual e custo de renderização sem mover regra para `GameState`.

Próximo refinamento: cachear chunks de bairros já visitados e descarregar bairros distantes por orçamento visual, mantendo seleção e eventos pontuais estáveis.

### 3.5. Processamento mensal por lote ativo

Status: **implementado inicial**.

Regra operacional:

- bairro bloqueado e sem atividade não deve entrar no ciclo mensal como lote econômico;
- a virada de mês usa subconjunto de lotes ativos para população/demanda e planejamento simples de NPCs;
- entram no subconjunto mensal: lotes disponíveis, comprados, em obra, em leilão, com dono, com prédio, com obra planejada ou com UPT ocupada;
- lotes bloqueados sem dono, sem obra e sem ocupação continuam no estado do mapa, mas não participam da rotina mensal;
- `GameState` apenas solicita o subconjunto por `get_monthly_active_map_lots()` e passa aos processadores;
- `MapState` define a regra de filtro em `get_monthly_active_lots()`.

Motivo:

- no início do jogo, mesmo com apenas a primeira fatia de 25% do bairro inicial liberada, a lógica mensal não deve varrer os 2.000 lotes visuais como se todos fossem jogáveis;
- bairros bloqueados devem ficar encobertos/congelados até liberação territorial ou mudança pontual;
- isso reduz engasgo de virada de mês sem alterar compra, leilão, construção ou desbloqueio.

### 4. Refatoração interna de `lot.gd`

Status: **parcial**.

Separar a aplicação visual em funções por modo:

- `_get_ownership_color()`;
- `_get_vocation_color()`;
- `_get_class_color()`;
- `_get_upt_color()`;
- `_get_activity_color()`;
- `_update_visual_accents()`.

Próximo refinamento: mover decisões de paleta para uma constante/tabela para facilitar manutenção e documentação.

O modo `region` já existe no runtime como `Bairro`: pinta cada bairro com cor própria, mantém faixa de classe e marcador de status, usa blocos contíguos ponderados por `playable_lots` da densidade v0.3 para evitar bairros espalhados ou comprimidos em poucos quadrados, e cria `RegionOverlays` com moldura/rótulo 3D por bairro.

Distribuição atual: `MapState` organiza os bairros em bandas retangulares proporcionais a `playable_lots`. Isso substitui a leitura anterior em faixa linear comprida e deixa a expansão territorial mais próxima de bairro/quadra.

Rótulos atuais: o mapa não mostra o nome de todos os bairros ao mesmo tempo. `RegionOverlays` rotula apenas o bairro selecionado/atual, a origem/projeto ativo e até 3 alvos imediatos de expansão. A moldura/cor territorial pode continuar aparecendo, mas o texto deve ser contextual e deve sumir no zoom próximo para não cobrir a inspeção de lotes.

O modo `expansion` usa a mesma base de overlays, mas agora os rótulos aparecem em uma linha para evitar corte vertical de nomes e exibem quantidade liberada/total mais o estágio territorial curto: `bloq.`, `previa`, `parcial`, `maduro`, `origem`, `projeto`, `obra` ou `livre`.

Próximo refinamento: mover a paleta para uma tabela documentada por bairro e trocar as molduras retangulares por áreas mais orgânicas.

### 5. Orquestração em `map_generator.gd`

Status: **parcial**.

`map_generator.gd` mantém `current_visual_mode` e repassa o modo para todos os lotes. Seleção de lote anexado resolve o lote principal da obra e destaca o conjunto de lotes vinculados, evitando que uma construção multi-lote pareça fragmentada.

Com a grade 50x40, as molduras e rótulos de bairro (`RegionOverlays`) são reconstruídos sob demanda. Alterações de lote em modo `ownership` apenas marcam a camada como pendente; a reconstrução acontece ao entrar em `region` ou `expansion`, mantendo o modo de jogo principal mais leve.

Na inicialização, `MapGenerator` cria primeiro terreno, guias e lotes ativos. `RoadLayer`, `NeighborhoodSectorLayer`, `QuadraLayer`, `RegionCovers`, `NeighborhoodContextLayer`, `StrategicLandmarks` e `RegionOverlays` entram em frames seguintes via bootstrap visual, com sinal `visual_bootstrap_completed` para testes e fluxos que precisam da cena completa.

Eventos pequenos de mapa agora usam atualização incremental:

- compra de lote;
- início/conclusão de construção;
- mudança de estado visual;
- início/finalização de leilão;
- progresso diário de construção quando o payload lista `updated_lots` ou `completed`.

Nesses casos, `MapGenerator` usa cache por `lot_id` e atualiza só os lotes afetados. `RoadLayer` e `QuadraLayer` não são recriados para esses eventos, reduzindo travadas perceptíveis quando obra termina, NPC compra/constrói ou a virada diária dispara atualizações visuais.

Bairros bloqueados usam `RegionCovers` e lotes bloqueados ficam ocultos em detalhe. O estado continua em `MapState`/dados, mas o mapa visual não precisa desenhar todos os lotes bloqueados como peças ativas.

Eventos territoriais amplos continuam podendo reconstruir camadas:

- carregamento de jogo;
- projeto de desbloqueio regional iniciado;
- bairro desbloqueado;
- infraestrutura regional atualizada.

Próximo refinamento:

- expor sinal `visual_mode_changed`;
- atualizar UI de controle se outro sistema mudar o modo diretamente;
- preservar modo visual em save/load ou preferência local se fizer sentido.

### 6. Testes de regressão visual/funcional

Status: **parcial funcional**.

Cobertura atual:

- mapa inicia em `ownership`;
- mapa cria `StrategicLandmarks` com marcos visuais simples para porto, centro, lagoa, farol/instituição, parque, dunas/turismo, ponte/transporte e órgãos do Governo Imperial distribuídos por bairro;
- `StrategicLandmarks` usa anchors como intenção de localização e assenta praça, ponto de serviços, posto local do Governo Imperial e marcos cívicos em um lote visual dentro do miolo de quadra mais próximo da malha local;
- `StrategicLandmarks` não instancia marcos de bairros não detalhados/focados como nós 3D, para que Porto Azul e órgãos distantes não pesem nem apareçam como prédios soltos na leitura de Nova Esperança;
- `StrategicLandmarkProgressProcessor` e `map.strategic_landmark_projects` consolidam o estado intermediário: planejado, obra institucional do Império por 60 a 90 dias, concluído/ativo;
- marcos em obra desenham canteiro, andaime e equipe do Império; marcos concluídos recuperam o volume final e ganham ambientação visual conforme tipo, como fila de serviço, movimento cívico, visitante, carga ou fluxo de transporte;
- Praça, ponto de serviços e posto local usam footprint compacto e centro de lote único, preservando leitura dos lotes ao redor;
- marcos não governamentais expõem metadados de clique e abrem `StrategicLandmarkDetailDialog`; órgãos `governance_*` abrem `GovernanceDetailDialog`;
- popups de marcos já mostram leitura territorial, bairro, tipo, papel, efeito atual e fase futura; marcos cívicos por população mostram história, motivo de surgimento, função urbana, efeito no bairro e evento relacionado;
- mapa cria `RoadLayer` com ruas locais, avenidas e acessos especiais;
- mapa cria `QuadraLayer` para leitura de quadras apenas nos bairros detalhados/liberados/focados;
- `QuadraLayer` alterna blocos 2x2, 3x2 e 2x3 dentro do mesmo bairro, com recortes visuais e miolos deslocados;
- `NeighborhoodSectorLayer` usa setores assimétricos com marcadores de canto, reduzindo a leitura de quatro retângulos rígidos;
- LOD distante mostra quadras e esconde a malha de lote individual;
- LOD médio mostra quadras, lotes e ruas locais;
- LOD próximo prioriza lote/construção e esconde a camada de quadras;
- bairro totalmente bloqueado cria `RegionCovers`;
- lote bloqueado não é renderizado em detalhe até liberação territorial;
- bairro inicial ocupa bloco retangular/banda compacta, não faixa linear comprida;
- bairro inicial libera 25% da UPT em setores compactos de 4x4, evitando três lotes isolados e preservando leitura de quadra;
- rótulos de bairro ficam limitados ao contexto atual e próximos alvos imediatos, e ficam ocultos no zoom próximo;
- lote comprado pelo jogador usa cor do jogador no preenchimento;
- compra/construção de lote atualiza o lote afetado sem recriar `RoadLayer` ou `QuadraLayer`;
- progresso diário de obra institucional não recria `StrategicLandmarks`; a camada só é refeita quando marco começa, conclui ou muda o recorte territorial;
- primeira resposta do mapa não espera a criação síncrona de todas as camadas auxiliares; testes aguardam `visual_bootstrap_completed` antes de validar a composição completa;
- obra em andamento comunica progresso por faixas visuais: base/material no início, volume baixo, volume médio, quase prédio e prédio sólido na conclusão;
- painel do lote mostra progresso textual da obra com percentual e dias restantes;
- construções concluídas têm volumes procedurais por categoria de ativo;
- seleção de construção multi-lote destaca os lotes vinculados ao lote principal;
- ruas locais ficam limitadas a bairros detalhados/liberados/focados, reduzindo ruído em bairros bloqueados;
- câmera inicial foca o bairro inicial jogável;

Nota de governança física:

- `nova_esperanca`, como bairro inicial, recebe um posto local do Governo Imperial para comunicar presença institucional básica no território;
- órgãos principais de governança ficam distribuídos em bairros estratégicos;
- bairros sem órgão principal recebem uma Unidade Distrital do Império;
- a evolução interativa desses órgãos está registrada no histórico `01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`.
- lote bloqueado fica escuro;
- filtros técnicos como `class` e `upt` seguem suportados por API, mas saem da barra principal do jogador;
- seleção continua funcionando sobre o modo visual.
- controle de UI muda o modo visual do mapa;
- cena principal instancia o seletor e conecta ao mapa real.

Cobertura adicional:

- `RegionUnlockProcessor.get_region_visual_states()` diferencia bloqueado, prévia, parcial, projeto disponível e projeto ativo;
- modo `expansion` mantém material/cor de projeto disponível no mapa real;
- rótulos de bairro usam linha única para reduzir corte visual.
- navegação do jogador altera foco, zoom, rotação e foco no lote selecionado.
- painel regional emite navegação para bairro pelo botão `Ver`;
- cena principal foca o centro do bairro solicitado e ativa o modo `region`.

Próximos testes:

- estados `mature` e `unlocked` em cenários reais completos de ciclo;
- lote de NPC usa cor do NPC;
- modo `vocation` troca preenchimento por vocação;
- modo `activity` destaca leilão/obra/bloqueio;
- legenda/filtro só aparece quando estiver sincronizado com o modo ativo.

Validação 2026-06-01:

- suíte focada `test_full_screen_functions.gd` após atualização incremental do mapa: **13/13 testes**, **147 asserts**;
- suíte focada `test_full_screen_functions.gd` após cobertura de bairro bloqueado: **13/13 testes**, **151 asserts**;
- suíte focada `test_balance_data.gd` após distribuição retangular de bairros: **33/33 testes**, **504 asserts**;
- suíte focada `test_full_screen_functions.gd` após distribuição retangular de bairros: **13/13 testes**, **151 asserts**;
- suíte focada `test_full_screen_functions.gd` após rótulos contextuais de bairro: **13/13 testes**, **152 asserts**;
- suíte focada `test_full_screen_functions.gd`: **13/13 testes**, **143 asserts**;
- suíte focada `test_ui_manager_22a.gd`: **14/14 testes**, **205 asserts**;
- suíte focada `test_balance_data.gd` + `test_full_screen_functions.gd`: **46/46 testes**, **588 asserts**;
- suíte focada `test_full_screen_functions.gd` + `test_ui_manager_22a.gd`: **26/26 testes**, **302 asserts**.
- suíte GUT completa: **182/182 testes**, **1309 asserts**.

Validação 2026-06-04:

- conferência direta em `Lot.gd`: fachadas residenciais/comerciais usam frente visual calculada por bounds e limites locais 2/3 de `RoadLayerBuilder`, com recuo e caminho de acesso;
- conferência direta em `StrategicLandmarkLayerBuilder`, `main.gd`, `StrategicLandmarkDetailDialog` e `GovernanceDetailDialog`: marcos de Nova Esperança, marcos estratégicos, marcos cívicos e órgãos do Governo Imperial já possuem metadados, colisão de clique e popup próprio;
- suíte focada `test_full_screen_functions.gd` + `test_ui_panels.gd`: **78/78 testes**, **499 asserts**.
- após variação de quadras/setores em `QuadraLayerBuilder` e `NeighborhoodSectorLayerBuilder`, mais espaçamento 2/3 nas ruas locais de `RoadLayerBuilder`, suíte focada `test_full_screen_functions.gd`: **13/13 testes**, **227 asserts**.
- após assentamento automático dos marcos por miolo de quadra em `StrategicLandmarkLayerBuilder`, suíte focada `test_full_screen_functions.gd`: **13/13 testes**, **239 asserts**.
- após alinhamento das fachadas de `Lot.gd` à malha 2/3 de `RoadLayerBuilder`, suíte focada `test_full_screen_functions.gd`: **13/13 testes**, **246 asserts**.
- após compactação e visibilidade por bairro detalhado em `StrategicLandmarkLayerBuilder`/`MapGenerator`, suíte focada `test_full_screen_functions.gd`: **13/13 testes**, **252 asserts**.
- após ciclo planejado -> em obra -> concluído para marcos estratégicos/cívicos/governamentais, suíte focada `test_full_screen_functions.gd`: **14/14 testes**, **266 asserts**.
- após centralização dos marcos locais em um único lote visual, suíte focada `test_full_screen_functions.gd`: **14/14 testes**, **283 asserts**.
- após otimização de inicialização/avanço diário removendo quadras e marcos de bairros não detalhados/focados, suíte focada `test_full_screen_functions.gd`: **14/14 testes**, **277 asserts**.
- após bootstrap visual fatiado em `MapGenerator`, suíte focada `test_full_screen_functions.gd`: **14/14 testes**, **277 asserts**.

---

## Critério de conclusão do plano

O plano estará concluído quando:

- o jogador entender o estado principal do mapa sem legenda;
- modos/filtros permitirem análise territorial específica;
- nenhum modo visual misturar informações demais;
- UI permitir alternar modos claramente;
- testes cobrirem os estados principais do mapa.

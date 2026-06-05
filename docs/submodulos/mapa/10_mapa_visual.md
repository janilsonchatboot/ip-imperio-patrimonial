# Submódulo 3.10 — Mapa Visual

## Responsabilidade

Representar visualmente regiões, lotes, estados e elementos territoriais.

O mapa visual deve comunicar estado territorial sem depender apenas de texto: região, classe, vocação, bloqueio, dono, leilão, construção, infraestrutura e desenvolvimento.

As referências visuais de "Parte 1" e "Parte 2" devem ser tratadas como visão de cidade expandida. No gameplay, o mapa deve indicar expansão **bairro por bairro**, mostrando bairros bloqueados, em prévia, parcialmente liberados e maduros sem sugerir que uma macroparte inteira foi liberada de uma vez.

Referências oficiais atuais:

- `333.png`, na raiz do projeto, é a referência principal para o mapa jogável: cidade costeira, bairros identificáveis, vias estruturantes, zonas coloridas por vocação, costa, rio, porto, centro urbano, turismo e áreas verdes.
- `111.png`, na raiz do projeto, é a referência para macrovisão de expansão: cidade em partes, ativos estratégicos, infraestrutura de larga escala, legenda e continuidade territorial.
- Cópias internas em `resources/images/startup_city_333.png` e `resources/images/startup_city_111.png` alimentam a tela inicial de carregamento do runtime.

Essas imagens guiam composição e legibilidade. Elas não substituem os dados de `neighborhoods.csv`, `region_upt_distribution.csv`, `road_infrastructure.csv` e regras de desbloqueio.

## Implementação atual

Parcial funcional avançado.

O protótipo possui mapa 3D em grade 50x40 com camadas visuais de leitura territorial.

Arquivos relacionados:

- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scripts/map/map_state.gd`
- `data/balance/road_infrastructure.csv`
- `scenes/ui/layout/map_mode_selector.tscn`
- `scripts/ui/layout/map_mode_selector.gd`
- `docs/submodulos/mapa/plano_implementacao_mapa_visual.md`
- `docs/submodulos/mapa/12_sistema_navegacao_mapa.md`
- `docs/submodulos/mapa/13_organizacao_bairros_quadras.md`

O mapa atual:

- cria 2.000 células/lotes visuais, aproximando a régua de densidade v0.3 de 1.990 lotes jogáveis;
- distribui os bairros em blocos retangulares/bandas proporcionais ao campo `playable_lots` de `region_upt_distribution.csv`, evitando tanto o espalhamento modular anterior quanto faixas lineares compridas que fariam um bairro atravessar o mapa inteiro;
- permite seleção de lote;
- mantém construções dentro do footprint do lote, com colisão selecionável e destaque azul no prédio quando o lote está selecionado;
- permite navegação operacional de câmera com pan, zoom, rotação, foco em lote e retorno ao centro;
- inicia focando o bairro inicial jogável, em vez de abrir sempre no centro global do mapa;
- permite foco em bairro pelo botão `Ver` do painel Região, ativando o modo visual `region`;
- diferencia visualmente lote disponível, selecionado, comprado, bloqueado, em leilão e em obra;
- exibe construções em blocos procedurais diferenciados por categoria do catálogo, com detalhes iniciais por tipo: porta/janelas/telhado em residenciais, vitrine/toldo/placa em comerciais, terraço/deck em turismo, doca em logística e cornija/escadaria/selo em institucional;
- comunica obra em andamento por altura, base/material, andaime discreto e progresso textual no painel do lote;
- inicia no modo visual `ownership`, priorizando propriedade/status no preenchimento do lote;
- mantém API inicial para modos `region`, `vocation`, `class`, `upt`, `activity` e `expansion`;
- possui seletor principal no HUD com Propriedade, Bairro, Obras e Gestão; filtros técnicos como Vocação, Classe, UPT e Expansão continuam suportados por API, mas não ficam na barra principal para evitar ruído e travamento perceptível;
- no modo `region`, pinta cada bairro com cor própria e mantém faixa de classe e marcador de status;
- cria a camada procedural `RegionOverlays`, com moldura e rótulo 3D por bairro, visível nos modos `region` e `expansion`;
- atualiza `RegionOverlays` sob demanda: em modo padrão o mapa marca a camada como pendente, mas só reconstrói molduras/rótulos quando o jogador entra nos modos `region` ou `expansion`, reduzindo custo visual na grade 50x40;
- os rótulos de bairro são contextuais: aparecem para o bairro selecionado/atual, projeto ativo/origem e até 3 alvos imediatos de expansão, evitando listar todos os bairros ao mesmo tempo; no zoom próximo, o texto dos overlays fica oculto para não cobrir a inspeção de lotes;
- no modo `expansion`, bairros podem aparecer como `blocked`, `preview`, `partial`, `mature`, `project_source`, `project_available`, `project_active` ou `unlocked`;
- exibe faixa de classe (`ClassBand`) somente no modo de classe;
- exibe barra de ocupação UPT (`UptMarker`) somente no modo UPT;
- usa cor do jogador/NPC no preenchimento do lote no modo de propriedade;
- desenha guias territoriais iniciais para costa, rio, porto e aeroporto;
- desenha a camada procedural `StrategicLandmarks`, com marcos visuais simples para porto, centro urbano, lagoa, instituição/farol, parque, dunas/turismo, ponte/transporte e órgãos do Governo Imperial distribuídos por bairro;
- os marcos estratégicos não governamentais têm colisão/metadados de clique e abrem `StrategicLandmarkDetailDialog`, explicando nome, bairro, tipo, papel territorial, efeito atual e fase futura;
- marcos cívicos gerados por população, como `Monumento da Biblia Crista`, `Igreja Crista da Cruz Vazia` e `Delegacia de Policiamento Imperial`, usam popup informativo de local, separado da Central de Gestão; o card mostra história da construção, por que surgiu, função na cidade, efeito no bairro e evento relacionado;
- os órgãos do Governo Imperial (`governance_*`) continuam com colisão/metadados próprios e abrem o popup institucional `GovernanceDetailDialog`;
- `MapGenerator` atua como coordenador visual: cria materiais, compõe camadas, aplica LOD e encaminha eventos; desenho interno de camada deve ficar em builders especializados;
- `MapGenerator` não bloqueia mais a primeira resposta criando todas as camadas no `_ready()`: terreno, guias e lotes ativos entram primeiro, e as camadas urbanas auxiliares são montadas nos frames seguintes;
- o bootstrap visual emite `visual_bootstrap_completed`, permitindo que testes e fluxos que exigem a cena completa aguardem a composição final sem mover regra de domínio para o gerenciador visual;
- `Main` mantém a imagem `333` na frente enquanto o bootstrap visual ocorre e remove o overlay quando o mapa está pronto para assumir;
- `RoadLayerBuilder` desenha a camada procedural `RoadLayer` com ruas locais nos bairros detalhados/liberados/focados, avenidas principais, estrada costeira, ponte/acesso, corredor logístico e via portuária;
- `NeighborhoodSectorLayerBuilder` desenha `NeighborhoodSectorLayer`, dividindo o bairro focado em setores de liberado, próxima abertura e bloqueado;
- `NeighborhoodContextLayerBuilder` desenha `NeighborhoodContextLayer`, com rótulo discreto do bairro atual/focado e percentual liberado;
- `StrategicLandmarkLayerBuilder` desenha `StrategicLandmarks`, incluindo marcos territoriais, cívicos e governamentais;
- `RegionCoverBuilder` desenha `RegionCovers`, mantendo bairros fora do foco/desbloqueio como cobertura congelada simples;
- a malha local do bairro detalhado alterna rua e calçada em intervalos visuais 2/3 por bairro/eixo, e a quadra visual acompanha essa leitura com blocos 2x2, 3x2 e 2x3 sem criar domínio econômico novo;
- marcos estratégicos, cívicos e governamentais usam `anchor_x`/`anchor_z` como intenção, mas são assentados em um lote visual dentro do miolo de quadra mais próximo para não cair sobre ruas locais;
- marcos de bairros sem detalhe/foco não são instanciados como nós 3D, evitando custo visual e prédios grandes de Porto Azul ou órgãos distantes misturados ao bairro inicial;
- mantém ruas como infraestrutura visual não clicável nesta fase, sem substituir a seleção dos lotes;
- `QuadraLayerBuilder` desenha a camada procedural `QuadraLayer` apenas para bairros detalhados/liberados/focados, agrupando visualmente lotes em quadras sem criar domínio econômico novo, com material por vocação/uso dominante, calçadas, esquinas e miolo visual mais legíveis;
- mantém `QuadraLayer` visível nos modos `region`/Bairro e `expansion` mesmo em zoom próximo, para que a aba de bairro explique quadras, setores e desbloqueio em vez de parecer uma tela vazia;
- usa LOD por distância de câmera: visão distante mostra cidade/quadras e oculta lote individual; visão média mostra quadras, lotes e ruas locais; visão próxima prioriza lote, construção e marcadores do modo ativo;
- mantém bairros totalmente bloqueados fora do foco como cobertura visual simples (`RegionCovers`) e deixa seus lotes bloqueados fora da renderização detalhada até liberação territorial;
- quando o jogador foca um bairro, todos os lotes daquele bairro aparecem em detalhe; lotes ainda bloqueados ficam visíveis com cor de bloqueio, em vez de serem cobertos por uma película sobre o bairro;
- o bairro inicial possui marcos não econômicos próprios (`Praça de Nova Esperança` e `Ponto de Serviços de Nova Esperança`), clicáveis e documentados via `StrategicLandmarkDetailDialog`;
- os marcos locais de Nova Esperança são reposicionados automaticamente para quadras compatíveis com a malha 2/3, mantendo leitura de praça, serviços e posto institucional;
- os marcos locais de Nova Esperança usam footprint compacto e não devem ocupar dois lotes visuais;
- atualiza compra, obra, conclusão, leilão e mudança visual por `lot_id` quando o evento traz o lote afetado, evitando varrer os 2.000 lotes e recriar `RoadLayer`/`QuadraLayer` em cada evento pequeno;
- seleciona o lote principal quando o clique cai em área anexada e destaca os lotes vinculados à mesma construção;
- mantém recuo visual nos prédios procedurais para que construção, porta e janela não invadam rua ou calçada;
- calcula uma frente visual (`frontage`) por lote/conjunto a partir dos mesmos limites locais 2/3 usados em `RoadLayerBuilder` e orienta porta, janela/vitrine, acesso interno e recuo para esse lado;
- mantém reconstrução completa do mapa visual apenas para carregamento e eventos territoriais amplos, como projeto/desbloqueio regional e atualização de infraestrutura;
- carrega dados viários por bairro: `road_access`, `street_quality`, `main_access`, `local_road_type`, `main_road_type`, `unlock_road_type` e `logistics_access`;
- atualiza a leitura visual quando ocorre compra, construção, leilão ou mudança de estado visual;
- ainda não desenha contornos orgânicos de bairros, ferrovias, zonas completas ou identidade final dos órgãos do Governo Imperial.
- não exibe legenda fixa no runtime enquanto as cores e marcadores ainda não tiverem leitura inequívoca no mapa.

## Integrações

- Estados visuais dos ativos.
- Terrenos.
- Bairros.
- Infraestrutura regional.
- UI de seleção.
- Leilões.
- Construções.
- Participantes/NPCs.
- EventBus.

## Pendências

- Exibir dica/tooltip discreta dos controles de navegação do mapa sem poluir a tela.
- Evoluir molduras retangulares de bairro para áreas/contornos mais orgânicos.
- Evoluir a malha viária de bandas simples para ruas com hierarquia visual melhor, leitura viária mais real por lote e integração com desbloqueio de obra.
- Evoluir `QuadraLayer` de calçadas/esquinas/miolos iniciais para contornos de quadra mais orgânicos por bairro.
- Evoluir `StrategicLandmarks` de volumes procedurais simples para ícones/modelos coerentes com o 22B.
- Aproximar a composição do mapa jogável da referência `333.png`: bairros reconhecíveis, zonas por vocação, marcos urbanos e vias principais.
- Usar `111.png` como referência de expansão macro, sem transformar a liberação jogável em macroparte liberada de uma vez.
- Evoluir `RegionCovers` e streaming/chunk por bairro: manter bairros fora do foco congelados e criar detalhes apenas para bairros liberados, focados ou alterados por evento pontual.
- Evoluir a representação de estado de liberação do bairro para ficar mais estética e sincronizada com filtros, agora que `NeighborhoodSectorLayer` já indica liberado/próxima abertura/bloqueado no bairro focado.
- Evoluir o seletor de modo visual para filtros/legendas sincronizadas quando as cores e marcadores estiverem visualmente consistentes.
- Refinar suporte visual para áreas bloqueadas e leilões.
- Representar elementos inspirados em Natal/RN com identidade fictícia: pontes, ferrovias, zonas e áreas especiais.
- Exibir dono/participante e personalidade do NPC proprietário quando aplicável.
- Persistir e restaurar o estado visual a partir dos dados do mapa.
- Melhorar materiais, iluminação local, labels opcionais e leitura em zoom.

## Navegação atual

Detalhe operacional: [[docs/submodulos/mapa/12_sistema_navegacao_mapa|3.12 — Sistema de Navegação do Mapa]].

- Clique esquerdo seleciona lote.
- Botão do meio + arrastar move o mapa.
- Botão direito + arrastar gira a câmera.
- Roda do mouse aproxima/afasta.
- `W/A/S/D` ou setas movem a câmera.
- `Q/E` giram a câmera.
- `F` foca o lote selecionado.
- `Home` retorna ao centro.
- Botão `Ver` no painel Região foca o bairro e liga o modo Bairro/Região.

## Critério de conclusão

O submódulo estará completo quando o mapa comunicar bairro, classe, estado, dono e vocação sem depender apenas de texto.

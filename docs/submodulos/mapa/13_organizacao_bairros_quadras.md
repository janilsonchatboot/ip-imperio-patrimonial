# Submódulo 3.13 — Organização de Bairros e Quadras

## Responsabilidade

Organizar o desdobramento visual e funcional do mapa em unidades menores que ajudem a construir a cidade sem criar novos módulos oficiais.

Este submódulo pertence ao **Módulo 3 — Mapa, Regiões e UPT**. Ele não altera a árvore oficial de 24 módulos.

## Decisão de arquitetura

O projeto não deve criar um submódulo para cada bairro como regra padrão.

A estrutura oficial deve ser:

- um submódulo para a organização bairro/quadra;
- dados por bairro em CSV/JSON;
- possíveis fichas de bairro apenas como apoio quando um bairro precisar de tratamento especial.

Motivo: criar 22 submódulos de bairro aumentaria a manutenção documental e desviaria o foco da implementação. A regra central deve ser única, com dados parametrizados por bairro.

## Conceitos

### Bairro

Unidade territorial principal do gameplay.

Responsabilidades:

- vocação;
- classe;
- UPT total;
- quantidade planejada de lotes;
- estado de bloqueio/desbloqueio;
- infraestrutura regional;
- população, demanda e maturidade;
- conexão com bairros vizinhos;
- ordem de liberação por projetos.

No mapa visual 50x40, bairros devem ocupar blocos retangulares ou bandas compactas, não faixas longas atravessando o mapa. A distribuição usa a ordem de acesso e o peso de `playable_lots`, mas a forma visual precisa favorecer leitura de bairro, quadra e expansão em área.

Regra prática:

- bairro é área compacta;
- liberação de 25% deve aparecer como subconjunto reconhecível dentro do bairro;
- a primeira fatia do bairro inicial usa setores compactos de 4x4 para parecer uma quadra/loteamento jogável, não três lotes isolados;
- bairro bloqueado pode aparecer coberto por `RegionCovers`;
- bairro liberado mostra lotes detalhados;
- bairro anterior só precisa rebuild visual quando receber evento próprio ou quando o jogador focar/mudar modo nele.

Referência visual:

- `333.png` orienta a forma de bairro jogável: áreas compactas com ruas internas, avenidas de separação, zonas por vocação e marcos de bairro.
- `111.png` orienta expansão macro: partes da cidade, infraestrutura e ativos estratégicos, sem alterar a regra de desbloqueio bairro por bairro.

Critério visual mínimo:

- um bairro comum deve parecer um conjunto de quadras conectadas, não um corredor de lotes;
- vias principais devem ajudar a entender onde termina um bairro e começa outro;
- ruas locais devem organizar o miolo de quadra;
- bairros bloqueados podem aparecer em prévia, mas com menos detalhe que o bairro atual/desbloqueado;
- próximos bairros de expansão podem receber rótulo discreto e contorno, mas não devem poluir a visão com todos os 22 nomes.

Fontes principais:

- `data/balance/neighborhoods.csv`;
- `data/balance/region_upt_distribution.csv`;
- `data/balance/region_adjacency.csv`;
- `data/balance/region_unlock_rules.csv`;
- `data/balance/road_infrastructure.csv`.

### Quadra

Unidade visual e operacional intermediária entre bairro e lote.

No estado atual, a quadra é uma leitura visual em `QuadraLayer`, alternando blocos 2x2, 3x2 e 2x3 quando o recorte permanece dentro do mesmo bairro. Ela ainda não é um domínio econômico persistido.

`QuadraLayer` também aplica material por vocação/uso dominante da área: residencial, comercial/serviços, turismo, institucional, verde/ambiental ou misto. Nos modos `Bairro`/`region` e `Expansão`, a camada permanece visível mesmo em zoom próximo para orientar setor, quadra e desbloqueio territorial.

Importante: esses agrupamentos são leitura visual, não autorização para criar domínio econômico novo. A malha de ruas locais do bairro detalhado alterna intervalos 2/3 no desenho visual para quebrar a grade rígida, mantendo leitura de acesso, ruas perimetrais e calçadas. Quadras 3x2/2x3 só agrupam a camada de leitura urbana quando continuam dentro do mesmo bairro, preservando lotes individuais, UPT e clique.

Além da malha interna, todo bairro detalhado/focado deve receber uma rua perimetral externa com calçadas para evitar que lotes de borda pareçam presos fora da malha urbana. Essa via de contorno não pode ocupar a área útil dos lotes nem ficar sob construções.

Construções procedurais devem respeitar recuo visual dentro do lote. Em lote simples, o volume principal usa footprint reduzido para preservar calçada, rua e área de clique. Em lotes anexados, a construção ocupa a área combinada, mas ainda deixa margem para a leitura urbana. Portas, janelas e vitrines já existem como detalhe procedural, com acesso/calçada interna. A fachada usa a cadência da malha viária local para definir a frente visual do lote/conjunto; no futuro essa leitura pode evoluir para dados viários persistidos por lote.

Responsabilidades previstas:

- melhorar leitura visual do mapa;
- reduzir ruído da malha de lotes em zoom distante;
- organizar ruas locais e avenidas;
- permitir no futuro desbloqueios menores dentro de um bairro;
- servir como base para estética urbana, esquinas, praças, miolos de quadra e áreas técnicas.

### Lote

Unidade jogável de compra, construção, leilão, propriedade, UPT e renda.

Responsabilidades:

- status;
- dono;
- preço;
- UPT;
- construção;
- estado visual;
- seleção;
- persistência em `map.lots`.

## Regras de implementação

- `GameState` permanece orquestrador/fachada fina.
- `MapState` concentra regras territoriais de lote, bairro, UPT, preço, desbloqueio e consulta.
- `RegionUnlockProcessor` concentra projetos e estados de expansão territorial.
- `MapGenerator` coordena as camadas visuais: lotes, ruas, quadras, overlays de região e guias geográficos.
- Lógicas visuais especializadas devem ficar em builders próprios do Módulo 3. Hoje `RoadLayerBuilder` desenha malha viária, `QuadraLayerBuilder` desenha leitura de quadras, `NeighborhoodSectorLayerBuilder` desenha setores de liberação do bairro focado, `NeighborhoodContextLayerBuilder` desenha o rótulo/contexto do bairro atual, `RegionCoverBuilder` desenha coberturas de bairros e `StrategicLandmarkLayerBuilder` desenha marcos territoriais/cívicos/governamentais.
- O ciclo de marcos fica fora do builder visual: `StrategicLandmarkProgressProcessor` controla planejado -> obra institucional do Império -> concluído, persistido em `map.strategic_landmark_projects`.
- Builders visuais recebem fachadas simples do `MapGenerator` e não devem depender diretamente de `GameState` quando o coordenador visual puder fornecer os dados necessários.
- `Lot` renderiza o estado do lote e obedece modos visuais/LOD.
- Quadras visuais não devem criar regras econômicas duplicadas.

## Fases recomendadas

### Fase 1 — Quadra visual

Status: implementado inicial avançado.

- `QuadraLayer` agrupa visualmente lotes em blocos 2x2, 3x2 e 2x3, limitados ao mesmo bairro.
- `QuadraLayer` usa cor/material por vocação dominante.
- `QuadraLayer` desenha calçadas, marcações de esquina, recortes visuais e miolo visual de quadra, sem criar domínio econômico novo.
- Miolos de quadra podem variar proceduralmente entre área verde, pátio, área técnica, praça pequena e caminho interno; essa variação é apenas visual.
- A malha de ruas e calçadas deve manter todo lote jogável com leitura de acesso.
- Prédios procedurais usam footprint com recuo para não invadir rua ou calçada.
- Prédios residenciais e comerciais possuem detalhes de fachada e acesso interno básico; a orientação da fachada segue a frente visual calculada pela malha viária local.
- LOD distante mostra cidade/quadras e esconde lote individual.
- LOD médio mostra quadras, lotes e ruas locais.
- LOD próximo prioriza lote, construção e marcadores.
- Modo Bairro e modo Expansão mantêm quadras visíveis mesmo no LOD próximo.

### Fase 2 — Quadra por bairro

Status: parcial funcional.

- Bairros passaram a ser distribuídos em blocos retangulares/bandas compactas, em vez de faixas lineares compridas.
- `NeighborhoodSectorLayer` divide o bairro focado em setores visuais assimétricos de liberado, próxima abertura e bloqueado.
- `NeighborhoodContextLayer` exibe o bairro atual/focado e percentual liberado.
- Quadras visuais já respeitam limite de bairro ao escolher recortes maiores; se não couberem, voltam ao bloco 2x2.
- Evitar que uma quadra atravesse visualmente dois bairros continua sendo regra de regressão.
- Usar cor/material discreto por estágio territorial do bairro.

### Fase 3 — Quadra funcional leve

Planejado.

- Permitir consulta agregada por quadra sem persistir economia duplicada.
- Exibir resumo de lotes disponíveis, comprados, bloqueados, em obra e em leilão.
- Apoiar painel regional e filtros de mapa.

### Fase 4 — Urbanismo por quadra

Parcial funcional.

- Introduzir miolos de quadra, praças, áreas técnicas e pequenos vazios urbanos.
- Calçadas, esquinas e miolo visual já existem como leitura inicial no `QuadraLayer`.
- O bairro inicial já possui `Praça de Nova Esperança` e `Ponto de Serviços de Nova Esperança` como marcos não econômicos e clicáveis.
- Diferenciar quadras residenciais, comerciais, turísticas, logísticas e institucionais.
- Conectar estética de ruas e avenidas à vocação do bairro.

### Fase 5 — Desbloqueio fino dentro do bairro

Parcial funcional.

- Manter a regra de expansão bairro por bairro.
- Dentro do bairro, liberar cerca de 25% da área/UPT por rodada.
- Usar quadras/setores compactos como apoio visual para mostrar quais partes do bairro entraram no mercado.
- Começar pelos lotes piores e mais baratos.

## Relação com o mapa visual

Este submódulo complementa:

- `10_mapa_visual.md`;
- `11_desbloqueio_bairros_projetos.md`;
- `12_sistema_navegacao_mapa.md`;
- `plano_implementacao_mapa_visual.md`.

## Critério de conclusão

O submódulo estará maduro quando o jogador conseguir entender:

- onde começa e termina um bairro;
- quais quadras estão acessíveis;
- quais quadras ainda estão bloqueadas;
- quais quadras concentram oportunidade, obra, leilão ou propriedade;
- como a expansão de 25% do bairro aparece fisicamente no mapa.

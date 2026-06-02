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

Fontes principais:

- `data/balance/neighborhoods.csv`;
- `data/balance/region_upt_distribution.csv`;
- `data/balance/region_adjacency.csv`;
- `data/balance/region_unlock_rules.csv`;
- `data/balance/road_infrastructure.csv`.

### Quadra

Unidade visual e operacional intermediária entre bairro e lote.

No estado atual, a quadra é uma leitura visual em `QuadraLayer`, agrupando blocos de 4x4 lotes. Ela ainda não é um domínio econômico persistido.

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
- `MapGenerator` concentra camadas visuais: lotes, ruas, quadras, overlays de região e guias geográficos.
- `Lot` renderiza o estado do lote e obedece modos visuais/LOD.
- Quadras visuais não devem criar regras econômicas duplicadas.

## Fases recomendadas

### Fase 1 — Quadra visual

Status: implementado inicial.

- `QuadraLayer` agrupa lotes em blocos de 4x4.
- LOD distante mostra cidade/quadras e esconde lote individual.
- LOD médio mostra quadras, lotes e ruas locais.
- LOD próximo prioriza lote, construção e marcadores.

### Fase 2 — Quadra por bairro

Parcial.

- Bairros passaram a ser distribuídos em blocos retangulares/bandas compactas, em vez de faixas lineares compridas.
- Ajustar quadras para respeitarem melhor limites de bairro.
- Evitar que uma quadra atravesse visualmente dois bairros quando a leitura ficar ruim.
- Usar cor/material discreto por estágio territorial do bairro.

### Fase 3 — Quadra funcional leve

Planejado.

- Permitir consulta agregada por quadra sem persistir economia duplicada.
- Exibir resumo de lotes disponíveis, comprados, bloqueados, em obra e em leilão.
- Apoiar painel regional e filtros de mapa.

### Fase 4 — Urbanismo por quadra

Planejado.

- Introduzir miolos de quadra, praças, áreas técnicas e pequenos vazios urbanos.
- Diferenciar quadras residenciais, comerciais, turísticas, logísticas e institucionais.
- Conectar estética de ruas e avenidas à vocação do bairro.

### Fase 5 — Desbloqueio fino dentro do bairro

Planejado.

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

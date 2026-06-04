# Histórico — Guia de construção visual do bairro inicial

Módulo pai: 3 — Mapa, Regiões e UPT
Submódulos relacionados: 3.10 — Mapa visual, 3.12 — Sistema de navegação do mapa, 3.13 — Organização de Bairros e Quadras
Módulo de acabamento relacionado: 22B — Interface, Gráficos e Manual do Jogador

Status: concluído como implementação inicial em 2026-06-03.

## Objetivo

Transformar o bairro inicial desbloqueado em uma área jogável legível, sem esperar a estética final do 22B.

O bairro inicial deve comunicar:

- onde começa e termina o bairro;
- qual parte está liberada;
- qual parte ainda está bloqueada;
- quais quadras têm função residencial, comercial, institucional, verde ou mista;
- quais ruas organizam o bairro;
- quais marcos não econômicos dão identidade urbana;
- quais construções são lotes jogáveis e quais elementos são apenas leitura territorial.

## Regra de arquitetura

- `GameState` permanece orquestrador/fachada fina.
- Regras de território continuam no Módulo 3.
- Renderização fica em `MapGenerator`, `Lot` e `MapVisualPalette`.
- Marcos de bairro não consomem UPT e não viram lote econômico.
- Quadras visuais não criam domínio econômico novo.

## Plano de 7 passos

### 1. Setores de 25% dentro do bairro

Status: implementado inicial.

O bairro focado é dividido em setores visuais compactos. Cada setor pode aparecer como:

- liberado;
- próxima abertura;
- bloqueado.

Objetivo: o jogador entende a lógica de expansão de aproximadamente 25% sem depender só de números no painel.

### 2. Quadras com função

Status: implementado inicial.

`QuadraLayer` passa a colorir quadras por vocação/uso dominante:

- residencial;
- comercial/serviços;
- turismo;
- institucional;
- verde/ambiental;
- misto.

Objetivo: o bairro deixa de parecer apenas uma grade cinza.

### 3. Ruas melhores

Status: implementado inicial.

As ruas continuam sem colisão e sem roubar clique dos lotes, mas a hierarquia visual passa a separar melhor:

- ruas locais;
- avenidas;
- vias especiais;
- acesso ao bairro.

Refinamento aplicado:

- calçadas leves nas quadras detalhadas;
- marcações discretas de esquina;
- miolo visual de quadra sem criar regra econômica nova.
- modo Bairro/Região e modo Expansão mantêm a leitura de quadras ativa mesmo com zoom próximo.

Próximo refinamento: calçadas e esquinas mais orgânicas por bairro.

### 4. Bloqueados dentro do bairro

Status: implementado inicial.

Lotes bloqueados dentro de bairro focado aparecem em detalhe com cor própria. Eles ficam indisponíveis, mas pertencem visualmente ao bairro.

Objetivo: evitar a sensação de película cobrindo o bairro e separar bloqueado de disponível.

### 5. Identidade do bairro

Status: implementado inicial.

`NeighborhoodContextLayer` exibe um rótulo flutuante do bairro atual/focado com progresso de liberação.

A identificação deve usar:

- texto legível acima da malha;
- linha guia ligando o rótulo ao bairro/setor correspondente;
- rótulo principal compacto, em uma linha, para não cobrir prédios e quadras;
- etiquetas de setor abreviadas (`Lib.`, `Prox.`, `Bloq.`), usadas como apoio visual e não como painel de dados;
- rótulos seletivos, sem listar todos os bairros ao mesmo tempo.

Regra: não listar todos os bairros ao mesmo tempo.

### 6. Marcos de bairro

Status: implementado inicial.

O bairro inicial recebe marcos não econômicos:

- Praça de Nova Esperança;
- Ponto de Serviços de Nova Esperança.

Eles são clicáveis e abrem `StrategicLandmarkDetailDialog`, explicando o que representam.

### 7. Construções por tipo

Status: implementado inicial.

Construções variam por categoria e porte, com obra mostrando progresso por altura e detalhes.

Refinamento aplicado:

- residenciais exibem porta, janelas e telhado;
- residenciais médios/verticais recebem faixas de pavimento;
- comerciais recebem vitrine, toldo e placa;
- turismo recebe terraço e área d'água/deck;
- logística recebe doca e portão;
- institucional recebe cornija, escadaria e selo;
- tudo continua sendo volume procedural simples, sem criar regra econômica nova.

Próximo refinamento: substituir volumes procedurais por modelos/ícones do 22B sem alterar UPT, lotes vinculados e regras de construção.

## Critério de conclusão desta etapa

O bairro inicial deve ser compreensível como bairro, não como grade solta:

- setor liberado visível;
- próximo setor indicado;
- bloqueados distinguíveis;
- quadras coloridas por função;
- ruas organizando a área;
- rótulo contextual do bairro;
- marcos urbanos clicáveis.

## Encerramento

Este guia foi movido para histórico porque seus 7 passos chegaram ao estado de implementação inicial. A próxima fase ativa passa a ser o refinamento visual/urbano do bairro inicial, registrado em `docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial.md`.

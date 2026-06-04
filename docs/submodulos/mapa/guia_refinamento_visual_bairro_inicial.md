# Guia — Refinamento visual do bairro inicial

Módulo pai: 3 — Mapa, Regiões e UPT
Submódulos relacionados: 3.10 — Mapa visual, 3.12 — Sistema de navegação do mapa, 3.13 — Organização de Bairros e Quadras
Módulo de acabamento relacionado: 22B — Interface, Gráficos e Manual do Jogador

## Objetivo

Evoluir Nova Esperança de protótipo funcional para bairro inicial legível e agradável, sem mudar regras econômicas e sem transferir lógica para `GameState`.

O foco desta fase é leitura visual:

- ruas com hierarquia clara;
- quadras menos retangulares e menos repetitivas;
- construções com identidade por categoria;
- marcos públicos integrados ao bairro;
- bloqueios e próxima abertura compreensíveis sem película;
- rótulos discretos que não cubram a cidade.

## Regra de arquitetura

- `GameState` continua orquestrador/fachada fina.
- `MapState` continua dono dos dados territoriais.
- `MapGenerator` e `Lot` continuam responsáveis por renderização procedural.
- O guia não cria novo módulo oficial.
- Qualquer estética final com modelos, ícones ou assets dedicados pertence ao 22B, mas pode usar este guia como especificação.

## Plano ativo

### 1. Ruas e calçadas com hierarquia

Status: implementado inicial avançado.

Objetivo:

- diferenciar rua local, avenida e acesso principal com largura/cor/altura;
- reduzir aparência de linhas pretas muito duras;
- manter ruas sem roubar clique dos lotes.

Critério:

- o jogador entende o eixo principal do bairro;
- quadras parecem organizadas por ruas, não por linhas aleatórias.

Implementado nesta fase:

- asfalto menos preto e com contraste mais urbano;
- avenidas e conectores principais com borda e faixa central discretas;
- calçadas usando a paleta oficial do mapa.
- ruas locais aumentadas para aparecerem como pistas entre quadras, com calçadas laterais próprias.
- a malha local abre rua a cada 2 lotes para evitar miolo sem acesso; a quadra visual também usa cadência 2x2 para acompanhar a rua local.
- cada bairro detalhado/focado recebe rua perimetral com calçadas, garantindo leitura de acesso para lotes nas bordas.
- a rua perimetral deve ficar fora do retângulo útil dos lotes, sem invadir base, construção ou área clicável do terreno.

Pendência real:

- validar visualmente em câmera próxima se algum lote ainda parece preso por causa de perspectiva, mesmo com rua/calçada procedural existente.

### 2. Quadras com miolo urbano

Status: implementado inicial.

Objetivo:

- variar miolos de quadra entre área verde, pátio, área técnica, praça pequena e calçada interna;
- evitar que todas as quadras pareçam iguais;
- manter quadra como camada visual, sem economia própria.

Critério:

- o bairro parece mais urbano mesmo antes da arte final.

Implementado nesta fase:

- miolos de quadra variam entre verde, pátio, área técnica, praça pequena e caminho interno;
- a variação é determinística por quadra e vocação dominante;
- a quadra continua sendo camada visual, sem criar domínio econômico ou persistência própria.

### 3. Marcos locais integrados

Status: implementado inicial.

Objetivo:

- praça, ponto de serviços e posto do Governo Imperial precisam parecer parte da malha, não blocos soltos;
- marcos devem ficar próximos de ruas e áreas públicas;
- popup dos marcos continua sendo a explicação textual.

Critério:

- clicando em marco público, o jogador entende por que ele existe naquele bairro.

Implementado nesta fase:

- `Landmark_Governo_Imperial_Local` existe no bairro inicial e abre contexto de governança;
- `Landmark_Praca_Nova_Esperanca` existe como marco comunitário não econômico e abre popup informativo;
- `Landmark_Servicos_Nova_Esperanca` existe como ponto de serviços e abre popup informativo;
- marcos estratégicos e órgãos do Governo Imperial foram distribuídos em bairros específicos;
- marcos cívicos dinâmicos por população entram via processador cívico, incluindo monumento bíblico cristão, igreja cristã com cruz vazia e delegacia imperial quando a regra de população permite.

Pendência real:

- melhorar a implantação urbana dos marcos para parecerem conectados por praça, calçada ou frente de rua, sem depender só de bloco/volume procedural.

### 4. Construções por porte

Status: implementado inicial.

Objetivo:

- manter diferença visual entre kitnet, casa, apartamento, loja e demais categorias;
- prédios maiores devem ocupar visualmente seus lotes anexados;
- obras continuam mostrando progresso por estágio.

Critério:

- duas construções de categorias diferentes não parecem apenas cubos de cores diferentes.

Implementado nesta fase:

- construções em lote simples usam footprint menor, mantendo recuo visual para rua e calçada;
- portas, vitrines e janelas existem como detalhes de fachada;
- a fachada usa heurística procedural por posição do lote/conjunto anexado, portanto nem sempre coincide com a rua visual mais próxima;
- quando a fachada não coincide com a rua, a construção deve expor calçada/acesso interno para não parecer isolada;
- construções multi-lote também deixam margem no conjunto anexado, sem mudar UPT, custo, renda ou regra econômica;
- áreas anexadas visuais foram reduzidas para não parecerem ocupar a frente inteira do lote.

Pendência real:

- evoluir a escolha da fachada para usar dados reais de acesso viário (`road_access`, rua local, avenida, rua perimetral ou calçada interna), em vez de depender apenas da paridade do lote.

### 5. Rótulos e leitura territorial

Status: parcial funcional.

Objetivo:

- rótulo principal compacto;
- etiquetas de setor curtas;
- linhas guia discretas;
- evitar texto cobrindo construção, rua ou lote selecionado.

Critério:

- a aba Bairro informa sem poluir.

### 6. Bloqueados e próxima abertura

Status: implementado inicial.

Objetivo:

- lote bloqueado dentro do bairro focado deve aparecer como parte do bairro;
- próxima abertura precisa ser clara, mas não gritar mais que lote disponível;
- bairro totalmente bloqueado fora do foco fica congelado/coberto.

Critério:

- o jogador distingue `disponível`, `bloqueado`, `próxima abertura`, `comprado` e `obra`.

Implementado nesta fase:

- bairro atual possui camada de contexto;
- setores visuais indicam liberado, bloqueado e próxima abertura;
- bairros bloqueados fora do foco permanecem simplificados/congelados;
- rótulos globais foram limitados ao contexto atual e próximos alvos imediatos.

### 7. Validação

Status: contínuo.

Testes mínimos:

- `test_full_screen_functions.gd` mantém `NeighborhoodSectorLayer`, `NeighborhoodContextLayer`, `QuadraLayer`, `RoadLayer` e marcos clicáveis;
- modo Bairro mantém quadras visíveis em zoom próximo;
- modo normal próximo continua priorizando lote/construção;
- construções residenciais exibem detalhes mínimos de categoria.

## Critério de conclusão

Este guia estará concluído quando Nova Esperança tiver leitura de bairro jogável com ruas, quadras, marcos, rótulos e construções procedurais coerentes, ainda sem exigir arte final do 22B.

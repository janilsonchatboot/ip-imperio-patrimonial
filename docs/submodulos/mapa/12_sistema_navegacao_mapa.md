# Submódulo 3.12 — Sistema de Navegação do Mapa

Status: parcial funcional avançado

## Responsabilidade

Transformar o mapa de uma cena de contemplação em uma ferramenta de navegação e decisão.

Este submódulo pertence ao **Módulo 3 — Mapa, Regiões e UPT** e se integra ao **Módulo 22 — Interface**.

Ele não cria um novo módulo oficial. A árvore oficial continua com 24 módulos.

## Escopo

O sistema de navegação do mapa controla:

- movimento/pan da câmera;
- zoom;
- rotação;
- foco no lote selecionado;
- retorno ao centro;
- seleção de lote por clique;
- foco em bairro a partir do painel regional;
- foco inicial automático no bairro jogável inicial;
- limites de navegação para manter o mapa enquadrado;
- modos de câmera por distância/foco;
- integração com `MapModeSelector`, `RightDock`, `RegionalInfoPanel` e `LotInfoPanel`.

## Implementação atual

Arquivo principal:

- `02_godot_project/ip---imperio-patrimonial/scripts/main/main.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/map/map_generator.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/ui/regional_info_panel.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/core/event_catalog.gd`

Testes:

- `02_godot_project/ip---imperio-patrimonial/tests/test_ui_manager_22a.gd`

Controles ativos:

| Entrada | Ação |
|---|---|
| Clique esquerdo | Seleciona lote |
| Botão do meio + arrastar | Move/pan no mapa |
| Botão direito + arrastar | Gira a câmera |
| Roda do mouse | Aproxima/afasta, permitindo inspeção próxima do lote/construção |
| `W/A/S/D` ou setas | Move/pan no mapa |
| `Q/E` | Gira a câmera |
| `F` | Foca o lote selecionado |
| `I` | Entra em inspeção próxima do lote selecionado |
| `Home` | Retorna ao centro do mapa |
| Botão `Ver` no painel Região | Foca o bairro no mapa e ativa modo Região |
| Abertura do jogo | Foca automaticamente o bairro inicial jogável |

Modos de navegação ativos:

| Modo | Uso |
|---|---|
| `strategic` | Visão padrão de cidade/cockpit territorial. Mantém distância maior, leitura de bairros e tomada de decisão macro. |
| `neighborhood_inspection` | Foco em bairro. Usado pelo botão `Ver` do painel Região, aproxima para ler quadras, vias e lotes do bairro sem entrar totalmente no nível da construção. |
| `street_inspection` | Inspeção próxima de lote/construção. Ativado por zoom forte, `F` ou `I` com lote selecionado. Reduz distância, baixa a câmera e diminui velocidade de pan para leitura pontual. |

O modo `street_inspection` atual é uma inspeção aproximada livre. Ele ainda não é um modo de navegação por ruas no estilo Google Maps, com colisão, câmera presa à via ou deslocamento por malha viária.

## API atual

`main.gd` expõe:

- `pan_map_navigation(screen_delta: Vector2)`;
- `rotate_map_navigation(yaw_delta: float)`;
- `zoom_map_navigation(distance_delta: float)`;
- `focus_map_on_selected_lot()`;
- `enter_selected_lot_inspection()`;
- `focus_map_on_world_origin()`;
- `focus_map_on_region(region_id: String)`;
- `get_map_navigation_state()`.

Essa API permite testes de regressão sem depender de evento físico de mouse/teclado. `get_map_navigation_state()` retorna foco, distância, yaw, pitch e modo de navegação.

`MapGenerator` também expõe:

- `get_region_center(region_id: String)`;
- `has_region(region_id: String)`.

`RegionalInfoPanel` emite `region_navigation_requested` quando o jogador usa o botão `Ver` em uma linha de bairro. `Main` consome esse evento, ativa o modo visual `region` e centraliza a câmera no bairro.

Na inicialização, `Main` também usa `GameState.get_initial_map_neighborhood_id()` para focar o primeiro bairro jogável e pedir ao `MapGenerator` que detalhe esse chunk. Isso evita começar a partida olhando uma área global sem utilidade imediata.

## Regra de design

O mapa deve funcionar como cockpit territorial:

- o jogador precisa conseguir chegar no lote/bairro de interesse;
- a câmera não deve ficar presa em uma visão fixa;
- a navegação não deve brigar com os docks laterais;
- o clique em lote continua sendo a ação principal de seleção;
- atalhos devem ser úteis, mas não obrigatórios para jogar.

## Pendências

- Criar dica visual discreta dos controles, provavelmente via tooltip/manual progressivo do Módulo 22.
- Adicionar botão de centralizar/focar lote no HUD se a navegação por teclado não for descoberta pelo jogador.
- Avaliar salvamento local de posição/zoom da câmera.
- Refinar limites de navegação com base no tamanho real do mapa, em vez de constante fixa.
- Criar transição suave para foco em lote/bairro.
- Avaliar colisões/oclusão do HUD em inspeção muito próxima.
- Evoluir foco por bairro para aceitar origem em outros painéis, como leilões, carteira e notícias.
- Planejar modo de rua completo: câmera em altura baixa, deslocamento por vias, colisão simplificada e leitura de frente de quadra.

## Critério de conclusão

Este submódulo estará completo quando o jogador conseguir:

- selecionar lote;
- navegar até qualquer bairro/lote disponível;
- alternar modos visuais sem perder orientação;
- focar lote ou bairro relevante;
- entender os controles sem precisar ler documentação externa.

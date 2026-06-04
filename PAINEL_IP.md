# Painel do Projeto IP — Império Patrimonial

Status: oficial
Função: painel de navegação e localização do projeto
Última atualização: 2026-06-04

Este painel é o guia rápido para uso no Obsidian e para navegação humana. A ordem prática de execução fica em `11_modulos/ORDEM_DE_IMPLEMENTACAO.md`.

## Guias oficiais ativos

- [[01_documentacao/CONTEXTO_PARA_IA|Contexto para IA]]
- [[PAINEL_IP|Painel IP]]
- [[11_modulos/ORDEM_DE_IMPLEMENTACAO|Ordem de Implementação]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|Documento Mestre]]
- [[11_modulos/MODULOS_OFICIAIS_IP|Módulos Oficiais]]
- [[11_modulos/ARVORE_DE_MODULOS|Árvore de Módulos]]
- [[01_documentacao/REGRAS_GERAIS_IP|Regras Gerais IP]]
- [[docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial|Guia — Refinamento visual do bairro inicial]]

## Regra de documentação

- `PAINEL_IP.md` e `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` são os dois guias vivos de implementação/localização.
- `docs/status_modulos_implementacao.md` é o registro detalhado do estado real por módulo.
- Evitar manter vários checklists paralelos.
- `11_modulos/MVP.md` e `issues_todo.md` foram movidos para histórico.

## Documentação histórica

- [[01_documentacao/historico/PLANEJAMENTO_IP_HISTORICO|Planejamento IP Histórico]]
- [[01_documentacao/historico/checklists/MVP_HISTORICO|MVP Histórico]]
- [[01_documentacao/historico/checklists/issues_todo_HISTORICO|Issues/TODO Histórico]]
- [[01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO|Guia histórico — Órgãos do Governo Imperial no mapa]]
- [[01_documentacao/historico/guias/20260603_guia_implementacao_bairro_inicial_HISTORICO|Guia histórico — Construção visual do bairro inicial]]

> Histórico serve apenas para rastrear decisões antigas. Em conflito com os guias oficiais, seguir os guias oficiais.

## Índices principais

- [[docs/modulos/_index|Índice dos módulos]]
- [[docs/submodulos/_index|Índice dos submódulos]]
- [[docs/regras/_index|Índice de regras]]
- [[docs/referencias/_index|Referências]]

## Módulos em foco

- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/submodulos/mapa/07_infraestrutura_regional|Infraestrutura Regional]]
- [[docs/submodulos/mapa/10_mapa_visual|Mapa Visual]]
- [[docs/submodulos/mapa/11_desbloqueio_bairros_projetos|Desbloqueio de Bairros e Projetos]]
- [[docs/submodulos/mapa/12_sistema_navegacao_mapa|Sistema de Navegação do Mapa]]
- [[docs/submodulos/mapa/13_organizacao_bairros_quadras|Organização de Bairros e Quadras]]
- [[docs/submodulos/mapa/plano_implementacao_mapa_visual|Plano de Implementação do Mapa Visual]]
- [[docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial|Guia — Refinamento visual do bairro inicial]]
- [[docs/modulos/interface|Módulo 22 — Interface]]
- [[docs/submodulos/interface/01_hud|HUD]]
- [[docs/submodulos/interface/03_paineis|Painéis]]

## Referências visuais do mapa

- `333.png` — referência principal do mapa jogável: bairros identificáveis, ruas/avenidas, zonas por vocação, costa, rio, porto, centro, turismo, áreas verdes e ativos estratégicos.
- `111.png` — referência de macrovisão/expansão: cidade em partes, legenda, infraestrutura ampla, continuidade territorial e ativos estratégicos.

Uso oficial:

- Módulo 3 define dados territoriais, UPT, bairros, lotes, ruas funcionais e desbloqueio.
- Módulo 22B aplica acabamento visual, ambientação, marcos urbanos e fluxo urbano.
- A expansão continua bairro por bairro, mesmo quando a referência visual mostra a cidade inteira.

## Módulos funcionais já ativos

- [[docs/modulos/nucleo|Módulo 1 — Núcleo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos e Construções]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]]
- [[docs/modulos/investimentos|Módulo 12 — Investimentos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]

## Dados e regras

- [[data/balance/neighborhoods.csv|Bairros e regiões]]
- [[data/balance/region_upt_distribution.csv|Distribuição UPT por região]]
- [[data/balance/region_adjacency.csv|Adjacência regional]]
- [[data/balance/region_unlock_rules.csv|Regras de desbloqueio regional]]
- [[data/balance/road_infrastructure.csv|Infraestrutura viária regional]]
- [[data/balance/property_types.csv|Catálogo de imóveis]]
- [[data/balance/rent_rules.csv|Regras de aluguel/custo fixo]]
- [[data/balance/revenues.csv|Receitas]]
- [[data/balance/upt.csv|Regras de UPT]]
- [[data/npcs/personalities.json|NPCs — Personalidades]]
- [[data/npcs/personality_efficiencies.json|NPCs — Eficiências]]
- [[data/npcs/relationship_rules.json|NPCs — Rivalidade]]
- [[data/participants/progression_rules.json|Participantes — Progressão]]

## Arquivos de implementação úteis

- [[02_godot_project/ip---imperio-patrimonial/project.godot|Projeto Godot]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/balance_catalog_loader.gd|BalanceCatalogLoader]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/game_state_snapshot_processor.gd|GameStateSnapshotProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/map_state.gd|MapState]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/map_generator.gd|MapGenerator]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/region_unlock_processor.gd|RegionUnlockProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/region_unlock_flow_processor.gd|RegionUnlockFlowProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/terrain_processor.gd|TerrainProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|AuctionProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_flow_processor.gd|AuctionFlowProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/npcs/npc_auction_executor.gd|NpcAuctionExecutor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/investment_processor.gd|InvestmentProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|MonthlyCycleProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|EconomyProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/professionals/professional_flow_processor.gd|ProfessionalFlowProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/ui_manager.gd|UIManager]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/dock_manager.gd|DockManager]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/regional_info_panel.gd|Painel regional]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd|Painel de lote]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/portfolio_panel.gd|Painel Carteira]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/investment_market_dialog.gd|Popup Bolsa Imperial]]

## Foco atual

Prioridade ativa: avançar o Módulo 3 no mapa visual.

Próximo bloco recomendado:

1. Implementar estado visual de liberação por bairro.
2. Melhorar modo `Expansão` para explicar bloqueio, prévia, projeto ativo, liberação parcial e maturidade.
3. Ajustar rótulos de bairro para não cortar nomes.
4. Conectar painel regional ao estado territorial real.
5. Registrar histórico simples de desbloqueios.

Andamento 2026-06-01:

- densidade territorial v0.3 aplicada: mapa 50x40, 2.000 células visuais, 1.990 lotes planejados, bairros comuns em torno de 70 a 100 lotes e bairros estratégicos acima disso;
- distribuição visual dos bairros ajustada para blocos retangulares/bandas compactas, evitando bairros como faixas lineares compridas;
- estados visuais territoriais adicionados ao modo `Expansão`;
- rótulos de bairro ajustados para linha única com estágio curto;
- rótulos de bairro agora são contextuais: bairro selecionado/atual, origem/projeto ativo e até 3 alvos imediatos de expansão;
- navegação do jogador adicionada ao mapa: pan, zoom, rotação, foco no lote e retorno ao centro;
- painel regional agora tem botão `Ver` para focar o bairro no mapa e ativar modo Região;
- seleção de lote construído agora destaca também o prédio, e o zoom permite inspeção próxima;
- paleta visual do mapa centralizada em `scripts/map/map_visual_palette.gd`: UI mantém Ink/Gold/Parchment, enquanto mapa usa verde urbano, areia, azul litoral, cinza asfalto e estados funcionais;
- malha viária básica adicionada ao mapa: ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária;
- `QuadraLayer` adicionado para leitura de quadras e LOD visual por zoom: distante mostra cidade/quadras, médio mostra quadras/lotes e próximo mostra lote/construção/marcadores;
- atualização visual incremental no mapa: eventos de compra, obra, conclusão, leilão e progresso de construção atualizam só o lote afetado quando há `lot_id`, sem recriar ruas/quadras;
- bairros totalmente bloqueados agora usam `RegionCovers`, e lotes bloqueados ficam fora da renderização detalhada até liberação territorial;
- virada mensal agora usa subconjunto de lotes ativos (`disponível`, `comprado`, `obra`, `leilão`, dono/prédio/UPT) para população/demanda e planejamento simples de NPCs, evitando processar os 2.000 lotes quando só poucos estão jogáveis;
- streaming inicial por bairro aplicado no mapa: a abertura cria nós 3D detalhados só para lotes não bloqueados; bairros bloqueados ficam como cobertura e bairros focados criam chunk sob demanda;
- pendente: dica visual dos controles, foco territorial a partir de outros painéis, histórico de desbloqueios e refinamento estético das ruas.

Andamento 2026-06-03:

- guia de implementação inicial do bairro movido para histórico após concluir seus 7 passos iniciais;
- guia ativo do mapa atualizado para `docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial.md`, focado em ruas, quadras, marcos, rótulos, bloqueios e construções mais legíveis;
- primeiro passo do guia ativo iniciado: avenidas e conectores principais agora usam asfalto menos preto, bordas e faixa central discreta, sem virar regra de domínio;
- `NeighborhoodSectorLayer` adicionado ao mapa para dividir o bairro focado em setores visuais de liberado, próxima abertura e bloqueado;
- `NeighborhoodContextLayer` adicionado com rótulo discreto do bairro atual/focado e percentual liberado;
- `QuadraLayer` passou a aplicar material por vocação/uso dominante, separando residencial, comercial, turismo, institucional, verde e misto, com calçadas, esquinas e miolo visual; nos modos Bairro e Expansão, permanece visível mesmo com zoom próximo;
- construções procedurais ganharam detalhes por categoria: porta/janelas/telhado em residenciais, vitrine/toldo/placa em comerciais, terraço/deck em turismo, doca em logística e cornija/escadaria/selo em institucional;
- bairro inicial recebeu marcos não econômicos clicáveis: Praça de Nova Esperança e Ponto de Serviços de Nova Esperança, ambos abrindo `StrategicLandmarkDetailDialog`;
- guia de órgãos do Governo Imperial no mapa foi concluído e movido para histórico em `01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`.

## Validação atual

- GUT: 182 testes, 1309 asserts.
- Pytest: 20 testes.
- Última suíte focada de mapa após distribuição retangular de bairros: `test_balance_data.gd`, 33 testes e 504 asserts; `test_full_screen_functions.gd`, 13 testes e 151 asserts.
- Última suíte focada de mapa após rótulos contextuais de bairro: `test_full_screen_functions.gd`, 13 testes e 152 asserts.
- Última suíte focada de mapa após cobertura de bairros bloqueados: `test_full_screen_functions.gd`, 13 testes e 151 asserts.
- Última suíte focada de mapa após atualização incremental: `test_full_screen_functions.gd`, 13 testes e 147 asserts.
- Última suíte focada de mapa após densidade v0.3: `test_balance_data.gd` + `test_full_screen_functions.gd` + `test_ui_manager_22a.gd`, 60 testes e 836 asserts.
- Última suíte focada de mapa após subconjunto mensal ativo: `test_balance_data.gd`, 34 testes e 510 asserts.
- Última suíte focada de mapa após paleta visual centralizada: `test_full_screen_functions.gd`, 13 testes e 152 asserts.
- Última suíte focada de mapa após streaming por bairro: `test_full_screen_functions.gd`, 13 testes e 152 asserts; tempo observado caiu de cerca de 210s para 31s.
- Última suíte focada de mapa após bairro inicial em setores/quadras/marcos/urbanismo de quadra: `test_full_screen_functions.gd`, 13 testes e 195 asserts.
- Última suíte de UI/navegação após bairro inicial em setores/quadras/marcos: `test_ui_manager_22a.gd`, 14 testes e 222 asserts.
- Última suíte de painéis após bairro inicial em setores/quadras/marcos: `test_ui_panels.gd`, 54 testes e 233 asserts.
- Última suíte de UI/navegação após streaming por bairro: `test_ui_manager_22a.gd`, 14 testes e 205 asserts.
- Última suíte completa após extração de catálogo, snapshot/save-load, fluxo de profissionais e fluxo de desbloqueio regional: GUT 231 testes e 1732 asserts.
- Suíte de painéis/dashboard: `test_ui_panels.gd` + `test_ui_manager_22a.gd`.
- Suíte de mapa relevante: `test_balance_data.gd`, `test_full_screen_functions.gd`, `test_ui_manager_22a.gd`.

## Ordem de consulta rápida

1. [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
2. [[PAINEL_IP|PAINEL_IP]]
3. [[11_modulos/ORDEM_DE_IMPLEMENTACAO|ORDEM_DE_IMPLEMENTACAO]]
4. [[docs/status_modulos_implementacao|Status dos Módulos]]
5. [[docs/modulos/_index|Índice dos Módulos]]
6. Código atual do projeto

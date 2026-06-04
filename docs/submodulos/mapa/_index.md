# Submódulos — Mapa, Regiões e UPT

Este índice organiza o Módulo 3.

## Separação de responsabilidades

O **Módulo 3 — Mapa, Regiões e UPT** guarda a estrutura territorial:

- regiões;
- bairros;
- lotes;
- UPT;
- classe;
- vocação;
- bloqueios;
- infraestrutura territorial;
- capacidade residencial;
- capacidade turística;
- leitura visual do mapa.

Outros módulos usam essa base:

- o Módulo 4 compra, vende, constrói e evolui ativos;
- o Módulo 6 calcula população e demanda;
- o Módulo 7 aprofunda vocação e localização;
- o Módulo 9 usa turismo e hotelaria;
- o Módulo 10 usa infraestrutura e utilidades;
- o Módulo 13 usa leilões;
- o Módulo 14 usa NPCs para disputar regiões e lotes.

## Submódulos

1. `01_regioes_bairros.md` — Regiões e bairros fictícios
2. `02_terrenos_lotes.md` — Terrenos e lotes
3. `03_upt_total_ocupada.md` — UPT total, ocupada e disponível
4. `04_vocacao_regional.md` — Vocação regional
5. `05_classe_localizacao.md` — Classe de localização
6. `06_areas_bloqueadas.md` — Áreas bloqueadas e desbloqueáveis
7. `07_infraestrutura_regional.md` — Infraestrutura regional
8. `08_capacidade_residencial.md` — Capacidade residencial
9. `09_capacidade_turistica.md` — Capacidade turística
10. `10_mapa_visual.md` — Mapa visual
11. `11_desbloqueio_bairros_projetos.md` — Desbloqueio de bairros e projetos
12. `12_sistema_navegacao_mapa.md` — Sistema de navegação do mapa
13. `13_organizacao_bairros_quadras.md` — Organização de bairros e quadras
14. `plano_implementacao_mapa_visual.md` — Plano operacional do mapa visual
15. `guia_refinamento_visual_bairro_inicial.md` — Guia ativo de refinamento visual do bairro inicial

## Documento de apoio

- `apoio_transportes_logistica.md` — Transportes e logística territorial como fator de conectividade do mapa.
- `11_desbloqueio_bairros_projetos.md` — Desbloqueio bairro por bairro por maturidade, infraestrutura e projetos urbanos.
- `12_sistema_navegacao_mapa.md` — navegação operacional de câmera, zoom, rotação, foco e seleção no mapa.
- `13_organizacao_bairros_quadras.md` — organização visual/funcional entre bairro, quadra e lote.
- `plano_implementacao_mapa_visual.md` — plano de 6 passos para consolidar modos visuais do mapa.
- `guia_refinamento_visual_bairro_inicial.md` — guia ativo para o próximo refinamento do bairro inicial.

## Fontes de dados

- `data/balance/neighborhoods.csv`
- `data/balance/json/neighborhoods.json`
- `data/balance/upt.csv`
- `data/balance/json/upt.json`
- `data/balance/property_types.csv`
- `data/balance/json/property_types.json`
- `data/balance/region_adjacency.csv`
- `data/balance/region_unlock_rules.csv`

## Código atual relacionado

- `02_godot_project/ip---imperio-patrimonial/scripts/map/map_generator.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/map/lot.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/map/map_state.gd`
- `02_godot_project/ip---imperio-patrimonial/scenes/map/Map.tscn`
- `02_godot_project/ip---imperio-patrimonial/scenes/map/LandPlot.tscn`
- `02_godot_project/ip---imperio-patrimonial/scenes/ui/layout/map_mode_selector.tscn`
- `02_godot_project/ip---imperio-patrimonial/scripts/ui/layout/map_mode_selector.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/main/main.gd`

## Regra central

Todo lote deve ter:

- `lot_id`;
- `owner_id`;
- `status`;
- `neighborhood_id`;
- `location_class`;
- `regional_vocation`;
- `lot_type_id`;
- `upt_capacity`;
- `upt_occupied`;
- preço calculado;
- estado visual;
- persistência.

O protótipo atual já liga lotes aos bairros dos CSVs, calcula preço por classe/demanda/UPT e persiste estado básico em `map.lots`. A regra territorial foi extraída para `MapState` e os projetos de desbloqueio foram extraídos para `RegionUnlockProcessor`, enquanto `GameState` permanece como orquestrador/fachada pública para os demais módulos. Ainda falta transformar isso em regiões visuais reais e expor histórico/projetos de desbloqueio na UI.

O avanço visual do mapa segue o plano operacional em `plano_implementacao_mapa_visual.md`: modo padrão por propriedade/status, modos separados para vocação/classe/UPT/atividade, seletor de modo no HUD, navegação operacional de câmera e testes de regressão visual.

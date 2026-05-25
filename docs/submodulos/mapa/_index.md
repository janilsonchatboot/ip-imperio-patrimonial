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

## Documento de apoio

- `apoio_transportes_logistica.md` — Transportes e logística territorial como fator de conectividade do mapa.

## Fontes de dados

- `data/balance/neighborhoods.csv`
- `data/balance/json/neighborhoods.json`
- `data/balance/upt.csv`
- `data/balance/json/upt.json`
- `data/balance/property_types.csv`
- `data/balance/json/property_types.json`

## Código atual relacionado

- `02_godot_project/ip---imperio-patrimonial/scripts/map/map_generator.gd`
- `02_godot_project/ip---imperio-patrimonial/scripts/map/lot.gd`
- `02_godot_project/ip---imperio-patrimonial/scenes/map/Map.tscn`
- `02_godot_project/ip---imperio-patrimonial/scenes/map/LandPlot.tscn`
- `02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd`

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

O protótipo atual já liga lotes aos bairros dos CSVs, calcula preço por classe/demanda/UPT e persiste estado básico em `map.lots`. Ainda falta transformar isso em regiões visuais reais e persistir histórico de desbloqueios/interesses.

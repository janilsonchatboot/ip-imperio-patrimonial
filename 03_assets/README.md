---
tipo: guia_assets
status: vigente
projeto: IP — Império Patrimonial
ultima_atualizacao: 2026-06-05
---

# Pipeline de Assets — IP

`03_assets` é a área de fonte, trabalho e staging dos assets. Ela fica fora do `res://` do Godot, então arquivos colocados aqui não são importados automaticamente pela engine.

O destino final de runtime é:

```text
02_godot_project/ip---imperio-patrimonial/resources/
```

## Fluxo Oficial

1. Guardar originais em `03_assets/source/raw/`.
2. Guardar arquivos editáveis em `03_assets/source/working/`.
3. Exportar versões otimizadas para `03_assets/export/godot/`.
4. Copiar apenas o asset final para `02_godot_project/ip---imperio-patrimonial/resources/...`.
5. Abrir o projeto no Godot ou rodar headless para gerar/atualizar `.import`.
6. Versionar o arquivo fonte final dentro de `resources/` e seu `.import`.

## Estrutura

```text
03_assets/
  source/
    raw/              # Originais pesados: PSD, BLEND, WAV bruto, scans, refs
    working/          # Arquivos de trabalho editáveis
  export/
    godot/
      textures/
        map_50x40/
          albedo/
          normal/
          orm/
          masks/
          atlases/
      ui/
      audio/
      models/
  licenses/
```

## Regras Para o Mapa 50x40

- Não criar uma textura única por lote.
- Usar atlas, tiles reutilizáveis, materiais compartilhados e variação procedural.
- Agrupar texturas do mapa em `textures/map_50x40/`.
- Preferir textura até 2048 px para atlas comum e até 4096 px apenas quando houver justificativa visual.
- Usar mipmaps em texturas 3D do mapa.
- Evitar PNG gigante sem compressão no runtime.
- Separar mapas por tipo:
  - `albedo/` para cor/base color;
  - `normal/` para normal map;
  - `orm/` para occlusion/roughness/metallic empacotado;
  - `masks/` para máscaras de região, seleção ou blend;
  - `atlases/` para tiles combinados.

## Convenção de Nome

Usar `snake_case` minúsculo:

```text
map_grass_urban_albedo_v01.png
map_grass_urban_normal_v01.png
map_grass_urban_orm_v01.png
map_lot_status_masks_v01.png
ui_panel_icon_bank_v01.png
```

Sufixos recomendados:

- `_albedo`
- `_normal`
- `_orm`
- `_mask`
- `_atlas`
- `_icon`

## Licenças

Todo asset externo deve ter origem registrada em:

```text
03_assets/licenses/ASSET_CREDITS.md
```

Se a licença não permitir uso comercial, modificação e redistribuição compatível com o projeto, o asset não deve entrar em `resources/`.

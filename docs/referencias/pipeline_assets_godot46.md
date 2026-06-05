---
tipo: referencia_tecnica
status: vigente
projeto: IP — Império Patrimonial
documento_normativo: true
modulos_relacionados: [3, 22]
ultima_atualizacao: 2026-06-05
---

# Pipeline de Importação de Assets — Godot 4.6

Este documento define como assets devem sair de `03_assets` e entrar no projeto Godot com importação, compressão e organização adequadas.

## Regra Central

`03_assets` é fonte e staging. O Godot importa apenas arquivos dentro de:

```text
02_godot_project/ip---imperio-patrimonial/
```

Destino final recomendado:

```text
02_godot_project/ip---imperio-patrimonial/resources/
```

Depois que um asset final entra em `resources/`, o Godot 4.6 gera um arquivo `.import` e um recurso comprimido em `.godot/imported/`.

## Diretórios de Runtime

```text
resources/
  textures/
    map_50x40/
      albedo/
      normal/
      orm/
      masks/
      atlases/
  models/
  audio/
  fonts/
  images/
  materials/
  themes/
```

## Texturas do Mapa 50x40

O mapa possui 50x40, ou seja, 2000 posições de lote. Por isso:

- não usar textura individual por lote;
- usar materiais compartilhados;
- usar atlas para variações de chão, ruas, calçadas, estados visuais e overlays;
- usar máscaras pequenas para seleção, dono, vocação, valor e gestão quando necessário;
- gerar variação visual por shader, material, cor, ruído ou dados do lote.

### Configuração de Importação Recomendada

| Tipo | Destino | Compressão | Mipmaps | Observação |
|---|---|---|---|---|
| Albedo de mapa 3D | `resources/textures/map_50x40/albedo/` | VRAM Compressed | Sim | Texturas repetidas ou atlas de terreno |
| Normal map | `resources/textures/map_50x40/normal/` | VRAM Compressed | Sim | Marcar como normal map no import |
| ORM/channel packed | `resources/textures/map_50x40/orm/` | VRAM Compressed | Sim | Occlusion/Roughness/Metallic por canal |
| Máscaras de overlay | `resources/textures/map_50x40/masks/` | Lossless ou VRAM, conforme uso | Não para pixel-perfect, sim para 3D | Usar resolução baixa quando possível |
| Atlas de tiles | `resources/textures/map_50x40/atlases/` | VRAM Compressed | Sim | Preferir 2048 px; 4096 px só com justificativa |
| UI/ícones | `resources/images/` ou `resources/themes/` | Lossless | Não | Evitar bleeding e blur |
| Splash/startup | `resources/images/` | Lossless ou Lossy | Não | Atual: PNG importado como `CompressedTexture2D` |

No Godot, conferir no painel Import:

- `Compress > Mode`: usar VRAM para texturas 3D do mapa; usar Lossless para UI.
- `Mipmaps > Generate`: ligado para texturas 3D; desligado para UI.
- `Process > Fix Alpha Border`: ligado para sprites/UI com alpha.
- `Normal Map`: ligado apenas para normal maps.

## Assets 3D

Regras para modelos:

- Exportar preferencialmente `.glb` para `resources/models/`.
- Usar materiais compartilhados em vez de material único por lote.
- Evitar geometria única pesada para todos os 2000 lotes quando MultiMesh, instâncias ou malhas procedurais resolverem.
- Separar source `.blend` em `03_assets/source/working/`, não em `resources/`.

## Áudio

Regras para áudio:

- Música e ambiência: OGG Vorbis em `resources/audio/`.
- SFX curtos: WAV ou OGG conforme tamanho/latência.
- Originais WAV pesados ficam em `03_assets/audio/source/` ou `03_assets/source/raw/`.

## Checklist Antes de Adicionar Asset ao Runtime

- O nome está em `snake_case`.
- A licença está registrada em `03_assets/licenses/ASSET_CREDITS.md`.
- O arquivo final está em `resources/`, não apenas em `03_assets`.
- O `.import` correspondente foi gerado pelo Godot.
- Textura 3D tem mipmaps quando usada no mapa.
- UI não tem mipmaps desnecessários.
- Não existe duplicação por lote no mapa 50x40.
- O tamanho do arquivo é proporcional ao uso visual.

## Validação

Após adicionar assets finais:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit
git diff --check
```

Se o asset alterar cena, UI ou mapa, rodar também o teste focado correspondente.

## Documentos Relacionados

- [[03_assets/README|Pipeline de Assets]]
- [[docs/modulos/mapa|Módulo 3 — Mapa]]
- [[docs/modulos/interface|Módulo 22 — Interface]]
- [[01_documentacao/CONTEXTO_PARA_IA|Contexto para IA]]

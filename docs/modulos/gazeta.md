# Módulo 20 — Jornal / Gazeta Patrimonial

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 23.

## Responsabilidade

Publicar notícias, reportagens, entrevistas, comunicados, rivalidades públicas, eventos econômicos e narrativa do mundo.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Notícias | `01_noticias.md` |
| 2 | Reportagens | `02_reportagens.md` |
| 3 | Entrevistas | `03_entrevistas.md` |
| 4 | Comunicados | `04_comunicados.md` |
| 5 | Rivalidades públicas | `05_rivalidades_publicas.md` |
| 6 | Eventos econômicos e sociais | `06_eventos_economicos_sociais.md` |
| 7 | Narrativa do mundo | `07_narrativa_mundo.md` |

## Implementação atual

- Não implementado como sistema ativo.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.

## Pendências principais

- Criar entidade NewsItem e fila de notícias.
- Criar gatilhos por eventos de leilão, compra, título, prisão, falência e parceria.
- Criar painel/UI da Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

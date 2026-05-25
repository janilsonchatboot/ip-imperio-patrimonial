# Submódulos — Módulo 20 — Jornal / Gazeta Patrimonial

Este índice organiza a documentação do Módulo 20 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

Observação: a Gazeta é o módulo oficial 20. O Documento Mestre usa a seção interna 23 para esse conteúdo; qualquer referência antiga a `Módulo 19 — Gazeta` deve ser tratada como erro de numeração.

## Responsabilidade do módulo

Publicar notícias, reportagens, entrevistas, comunicados, rivalidades públicas, eventos econômicos e narrativa do mundo.

## Regra consolidada

A Gazeta recebe eventos de todos os módulos principais e transforma esses eventos em notícia, reportagem, entrevista ou comunicado. No MVP, deve publicar notícias automáticas simples; no pós-MVP, evolui para jornal narrativo com entrevistas, provocações, escândalos e matérias especiais.

## Submódulos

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

- Parcial.
- `Gazeta` existe como autoload com fila `news_items`.
- `NewsItem` básico já é criado por `Gazeta.publish_news()`.
- A fila entra no snapshot/save-load por `GameState.gazeta.news_items`.
- Eventos iniciais de leilão, compra direta e construção já geram notícias automáticas.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.
- Regras consolidadas em `docs/regras/regras_gazeta.md`.

## Pendências macro

- Criar painel/UI da Gazeta.
- Criar templates de texto e critérios de publicação.
- Criar gatilhos de título, prisão, falência, multa, parceria, turismo, concessão e escândalo.

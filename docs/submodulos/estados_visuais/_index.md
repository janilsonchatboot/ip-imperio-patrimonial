# Submódulos — Módulo 5 — Estados Visuais dos Ativos

Este índice organiza a documentação do Módulo 5 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Representar visualmente o estado de terrenos, imóveis e negócios, conectando aparência com regra econômica, leilão, manutenção e governança.

## Relação com Terrenos

O Módulo 5 representa visualmente estados definidos pelo Módulo 4. Ele não substitui regras econômicas de propriedade, construção, manutenção ou leilão; apenas torna esses estados legíveis no mapa.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Terreno vazio | `01_terreno_vazio.md` |
| 2 | Obra em andamento | `02_obra_em_andamento.md` |
| 3 | Ativo concluído | `03_ativo_concluido.md` |
| 4 | Ativo premium/reformado | `04_ativo_premium_reformado.md` |
| 5 | Ativo degradado/abandonado | `05_degradado_abandonado.md` |
| 6 | Ativo em leilão | `06_ativo_em_leilao.md` |
| 7 | Ativo interditado ou em recuperação | `07_interditado_recuperacao.md` |

## Implementação atual

- Parcial.
- O mapa já diferencia lote disponível, selecionado, comprado, bloqueado, em leilão, em obra e ativo concluído.
- `visual_state` já é persistido em `GameState.map_lots`.
- A API central de estados visuais aceita os estados técnicos `area_anexada` e `area_anexada_concluida` usados por obras agrupadas.
- O fechamento mensal aplica degradação/recuperação inicial por contexto regional e o recálculo de receitas usa fator econômico por `visual_state`.
- Construções são representadas por geometria procedural simples e cores por estado.

## Pendências macro

- Melhorar obra em andamento e ativo concluído por tipo.
- Implementar ações de reforma/manutenção/premium, entrada em recuperação e interdição por governança.
- Expandir leilão visual para privado, venda privada expirada, forçado e concessão.

# Módulo 5 — Estados Visuais dos Ativos

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 8.5 e módulo oficial 5.

## Responsabilidade

Representar visualmente o estado de terrenos, imóveis e negócios, conectando aparência com regra econômica, leilão, manutenção e governança.

## Relação com o Módulo 4

Estados Visuais é módulo oficial próprio, mas depende diretamente de Terrenos, Imóveis e Construções. O Módulo 4 define o estado operacional/econômico do ativo; este módulo transforma esse estado em leitura visual no mapa.

Estados mínimos a representar: terreno vazio, obra em andamento, ativo concluído, premium/reformado, degradado/abandonado, em leilão, interditado e em recuperação.

## Submódulos oficiais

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
- `GameState.map_lots` já persiste `visual_state` por lote.
- `GameState.set_lot_visual_state()` centraliza mudanças de estado visual e emite `lot_visual_state_changed`.
- `Lot.gd` já aplica convenção visual procedural por cor para estados principais.
- Lotes e negócios de NPCs usam a cor `color_hex` do proprietário, permitindo identificar rapidamente qual concorrente controla cada ativo.
- O estado `under_construction` já aparece como obra em andamento e usa o visual de construção planejada.
- A obra em andamento usa altura procedural proporcional ao progresso e texto com percentual no painel.
- Obras que ocupam múltiplos lotes usam estados técnicos de anexação para os lotes secundários: `area_anexada` durante a obra e `area_anexada_concluida` após a conclusão.
- O fechamento mensal executa transições iniciais de degradação/recuperação por contexto regional e sincroniza o `visual_state` do lote com o ativo físico do participante.
- O recálculo de receitas aplica o fator de `occupancy_rules.csv` por `visual_state`, fazendo ativos degradados/interditados deixarem de gerar renda operacional.
- Construções são representadas por geometria procedural simples.

Estados ativos no MVP:

| Estado | Código |
|---|---|
| Terreno vazio | `terreno_vazio` |
| Obra em andamento | `obra_em_andamento` |
| Ativo concluído | `ativo_concluido` |
| Área anexada à obra | `area_anexada` |
| Área anexada ao ativo | `area_anexada_concluida` |
| Degradado/abandonado | `degradado_abandonado` |
| Em recuperação | `em_recuperacao` |
| Em leilão público | `em_leilao_publico` |
| Bloqueado | `bloqueado` |

## Pendências principais

- Melhorar visual de obra em andamento e adicionar ativo concluído por tipo, premium, abandonado, leilão privado/forçado/concessão e interdição.
- Criar ações de entrada em recuperação e interdição por governança/fiscalização.
- Definir convenção visual para cada estado sem depender de asset externo no MVP.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

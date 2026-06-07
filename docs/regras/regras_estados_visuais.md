# Regras — Estados Visuais dos Ativos

Módulos relacionados: 4, 5, 13, 15, 20 e 21.

## Regra central

Estado visual não é decoração. Ele deve transformar a situação econômica, operacional, jurídica e patrimonial do ativo em leitura rápida no mapa.

Todo lote ou ativo físico deve possuir `visual_state` persistido. Esse estado deve refletir se o ativo está vazio, em obra, ativo, premium, degradado, abandonado, em leilão, interditado ou em recuperação.

## Estados oficiais

| Estado | Código sugerido | Função |
|---|---|---|
| Terreno vazio | `terreno_vazio` | Lote sem construção; pode receber construção ou entrar em leilão. |
| Obra em andamento | `obra_em_andamento` | Construção iniciada, ainda sem receita plena. |
| Construção concluída / ativa | `ativo_concluido` | Ativo operacional, com receita e custos. |
| Reformada / ampliada / premium | `premium_reformado` | Ativo melhorado, com maior valor, atratividade e renda potencial. |
| Abandonado / fechado / degradado | `degradado_abandonado` | Ativo mal cuidado, com perda de valor, renda e atratividade. Ainda pode ter ocupação residual; apenas `interditado` e `bloqueado` zeram o uso. |
| Em leilão público | `em_leilao_publico` | Ativo em disputa pública imperial. |
| Em leilão privado | `em_leilao_privado` | Ativo privado em disputa entre interessados. |
| Venda privada expirada | `terreno_vazio` / `ativo_concluido` | Prazo privado venceu sem aceite; ativo volta ao estado normal do vendedor. |
| Em leilão forçado | `em_leilao_forcado` | Ativo em execução por dívida, multa, falência ou penalidade. |
| Em leilão de concessão | `em_leilao_concessao` | Ativo estratégico/concessão em disputa regulada. |
| Interditado | `interditado` | Ativo bloqueado por fiscalização, licença, risco ou penalidade. |
| Em recuperação | `em_recuperacao` | Ativo degradado/interditado/falido em retomada gradual. |

## Efeitos esperados

| Estado | Receita | Custos | Valor |
|---|---|---|---|
| Terreno vazio | Não gera | Baixo ou nenhum | Depende da região |
| Obra em andamento | Não gera plena | Alto ou já pago | Aumenta conforme progresso |
| Ativo concluído | Normal | Normal | Valor justo ativo |
| Premium/reformado | Maior | Pode subir ou cair por eficiência | Valor maior |
| Degradado/abandonado | Baixa ou zero | Pode continuar | Valor cai |
| Em leilão | Pode ficar bloqueada | Variável | Depende da disputa |
| Interditado | Zero ou quase zero | Pode continuar | Valor cai |
| Recuperação | Volta gradual | Alto no início | Recupera aos poucos |

## Integrações

- Mapa: mostra cor/forma/ícone do estado no lote.
- Terrenos e construções: definem estado operacional real.
- Leilões: alteram visual para disputa pública, privada, forçada ou concessão.
- Governança: pode gerar interdição e recuperação.
- Economia: estado visual deve refletir renda, manutenção, valor justo e risco.
- Gazeta: obras grandes, conclusão, leilão, interdição, degradação e recuperação podem virar notícia.
- Notificações: avisam risco, atraso, interdição, leilão e recuperação.
- NPCs: usam estado visual como sinal de oportunidade, risco ou rivalidade.

## Implementação atual no código

- `GameState` persiste `visual_state` em `map_lots`.
- `GameState.set_lot_visual_state(lot_id, visual_state, reason)` valida a transição manual e emite `lot_visual_state_changed`.
- `Lot.gd` aplica uma convenção visual procedural por cor para estados principais.
- Estados ativos no MVP: `terreno_vazio`, `obra_em_andamento`, `ativo_concluido`, `em_leilao_publico` e `bloqueado`.
- Estados reservados para próximos módulos: `premium_reformado`, `degradado_abandonado`, `em_leilao_privado`, `em_leilao_forcado`, `em_leilao_concessao`, `interditado` e `em_recuperacao`.

## Pendências

- Criar regras econômicas completas de manutenção, degradação, interdição e recuperação.
- Criar ícones ou geometrias procedurais dedicadas por estado.
- Integrar mudanças de estado com notificações e Gazeta.
- Fazer NPCs reagirem aos estados visuais como oportunidade ou risco.

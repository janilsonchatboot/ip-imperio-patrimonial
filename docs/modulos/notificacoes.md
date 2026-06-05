# Módulo 21 — Notificações, Eventos e Alertas

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 24.

## Responsabilidade

Emitir alertas operacionais, obrigações, oportunidades, riscos, notificações críticas e integrações com penalidades e Gazeta.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Alertas operacionais | `01_alertas_operacionais.md` |
| 2 | Obrigações e vencimentos | `02_obrigacoes_vencimentos.md` |
| 3 | Oportunidades | `03_oportunidades.md` |
| 4 | Riscos | `04_riscos.md` |
| 5 | Notificações críticas | `05_notificacoes_criticas.md` |
| 6 | Integração com penalidades | `06_integracao_penalidades.md` |
| 7 | Integração com Gazeta | `07_integracao_gazeta.md` |

## Implementação atual

- Parcial funcional.
- `NotificationManager` é autoload e roteia eventos do `EventBus` para o `ToastLayer` oficial da UI 22A.
- A camada visual não é criada pelo `NotificationManager`; ela é responsabilidade de `UIManager` + `ToastLayer`.
- Eventos importantes geram toast: Gazeta, compra de lote, construção concluída, leilão aberto/finalizado, contas pagas, fechamento mensal, eventos de crédito e compra/venda de papéis.
- Recalculo econômico de ativos gera sinais de Bolsa apenas quando a carteira muda em patamar relevante: valor total acima/abaixo de 12%, dividendos mensais acima/abaixo de 10% ou papel possuído com variação de preço acima/abaixo de 12%.
- Variações pequenas de papéis/dividendos são ignoradas para evitar ruído durante avanço rápido de dias.
- `day_started` continua existindo no núcleo, mas não gera toast de "Novo dia" para não poluir a aceleração diária.
- Notificações longas quebram linha no toast e não devem cortar texto.
- Há histórico em memória limitado por `max_history_entries`.

## Pendências principais

- Criar entidade Notification persistida.
- Criar caixa de entrada/alertas na UI.
- Integrar vencimentos, oportunidades, riscos, governança e Gazeta.
- Adicionar preferências de ruído/notificação por tipo de evento.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

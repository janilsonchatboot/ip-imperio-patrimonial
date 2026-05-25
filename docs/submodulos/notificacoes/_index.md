# Submódulos — Módulo 21 — Notificações, Eventos e Alertas

Este índice organiza a documentação do Módulo 21 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Emitir alertas operacionais, obrigações, oportunidades, riscos, notificações críticas e integrações com penalidades e Gazeta.

## Submódulos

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

- Não implementado como sistema de UI.
- EventBus já existe e pode servir de base para roteamento de eventos.

## Pendências macro

- Criar entidade Notification persistida.
- Criar caixa de entrada/alertas na UI.
- Integrar vencimentos, oportunidades, riscos, governança e Gazeta.

# Submódulos — Módulo 15 — Sistema de Governança Patrimonial

Este índice organiza a documentação do Módulo 15 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar órgãos físicos no mapa, fiscalização, notificações institucionais, multas, processos, acordos, concessões e relação com o Império.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Órgãos físicos no mapa | `01_orgaos_fisicos_mapa.md` |
| 2 | Fiscalização | `02_fiscalizacao.md` |
| 3 | Notificações institucionais | `03_notificacoes_institucionais.md` |
| 4 | Multas e processos | `04_multas_processos.md` |
| 5 | Acordos | `05_acordos.md` |
| 6 | Relação com concessões | `06_relacao_concessoes.md` |
| 7 | Relação com o Império | `07_relacao_imperio.md` |

## Guias auxiliares

| Guia | Documento |
|---|---|
| Órgãos do Governo Imperial no mapa | `../../../01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md` |

## Implementação atual

- Parcial funcional.
- `GovernanceProcessor` executa checagens mensais de contas atrasadas, profissionais obrigatórios, reputação institucional e estado legal.
- `AnnualAuditProcessor` gera auditoria anual estrutural para `year_started`, com risco por participante, pendências, reputação institucional, restrições e achados.
- `GameState` aplica multas, reputação, escalada legal e eventos para jogador e NPCs.
- O painel genérico de Governança no `RightDock` já expõe o estado operacional atual e oferece atalho `Detalhes do Império`.
- O mapa visual já distribui órgãos institucionais na camada `StrategicLandmarks`: órgãos principais em bairros estratégicos e unidades distritais nos demais.
- Órgãos `governance_*` são clicáveis no mapa e abrem `GovernanceDetailDialog`, popup institucional para leitura de órgão, bairro, estado legal, reputação, contas pendentes e funções do Império.

## Pendências macro

- Conectar órgãos clicáveis do mapa a casos institucionais reais.
- Expandir fiscalização, processos, acordos e notificações.
- Integrar concessões reguladas, Gazeta, histórico e UI dedicada.

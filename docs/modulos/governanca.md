# Módulo 15 — Sistema de Governança Patrimonial

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 18.

## Responsabilidade

Controlar órgãos físicos no mapa, fiscalização, notificações institucionais, multas, processos, acordos, concessões e relação com o Império.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Órgãos físicos no mapa | `01_orgaos_fisicos_mapa.md` |
| 2 | Fiscalização | `02_fiscalizacao.md` |
| 3 | Notificações institucionais | `03_notificacoes_institucionais.md` |
| 4 | Multas e processos | `04_multas_processos.md` |
| 5 | Acordos | `05_acordos.md` |
| 6 | Relação com concessões | `06_relacao_concessoes.md` |
| 7 | Relação com o Império | `07_relacao_imperio.md` |

## Implementação atual

- Parcial funcional.
- `scripts/core/governance_processor.gd` processa governança mensal para jogador e NPCs a partir de `GameState.advance_day()`.
- O fluxo atual lança multa por contas pendentes vencidas após carência, penalidade de reputação institucional, bônus por mês limpo, escalada de estado legal e multa por profissional obrigatório ausente.
- As regras vêm de `governance_rules.csv`, incluindo teto de 2% para multa por atraso, penalidade/bônus reputacional, limites de reincidência e teto de 10% do imóvel afetado para multa por ausência de contador/gerente.
- Profissional obrigatório depende do ativo construído (`requires_accountant`/`requires_manager`), não apenas do nível do jogador.
- `GameState` aplica os resultados como `pending_bills`, sem desconto automático direto no caixa, ajusta reputação/estado legal e emite eventos `governance_fine_applied` e `governance_legal_state_changed`.
- `GovernanceProcessor.try_regularize_participant()` regulariza automaticamente participantes `notificado`/`restrito` quando todas as contas/multas pendentes estão pagas e não há profissional obrigatório faltando.
- A regularização remove restrições derivadas do estado legal e zera `governance_infraction_count`, mas não recupera reputação perdida; estados `bloqueado`/`falido` continuam exigindo fluxo institucional futuro.
- A interface já possui painel genérico de Governança no `RightDock`, via `BackendModulePanel`, exibindo estado legal, restrições, reputação e contas pendentes, com atalho `Detalhes do Império`.
- O mapa visual já possui malha institucional inicial em `StrategicLandmarks`: posto local do Governo Imperial em `nova_esperanca`, órgãos principais distribuídos por bairros estratégicos e unidades distritais nos demais bairros.
- A presença física desses órgãos não nasce pronta: `StrategicLandmarkProgressProcessor` coloca cada órgão elegível como obra institucional do Império por 75 a 90 dias, conforme porte, antes de virar órgão ativo no mapa.
- Órgãos `governance_*` são clicáveis no mapa e abrem `GovernanceDetailDialog`, popup institucional com dados do órgão, bairro, estado legal, reputação, contas pendentes e funções relacionadas ao Império.

## Pendências principais

- Conectar a malha visual de órgãos físicos a casos institucionais reais.
- Expandir fiscalização para vistorias, auditorias, processos e acordos.
- Integrar concessões reguladas, notificações institucionais avançadas, Gazeta e histórico de reincidência.
- Criar UI dedicada de governança quando o painel genérico não for mais suficiente.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

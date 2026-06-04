# Módulo 16 — Penalidades, Prisão e Gestão Assistida

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 19.

## Responsabilidade

Controlar infrações, reincidência, prisão, restrições de ação, gestão assistida, falência durante restrição e consequências legais.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Infrações | `01_infracoes.md` |
| 2 | Reincidência | `02_reincidencia.md` |
| 3 | Prisão | `03_prisao.md` |
| 4 | Restrições de ação | `04_restricoes_acao.md` |
| 5 | Gestão assistida | `05_gestao_assistida.md` |
| 6 | Falência durante restrição | `06_falencia_durante_restricao.md` |
| 7 | Consequências legais | `07_consequencias_legais.md` |

## Implementação atual

- Parcial funcional como estado legal, restrições operacionais e consequência inicial.
- `Participant.set_legal_state()` aplica efeitos práticos para `regular`, `notificado`, `restrito`, `bloqueado` e `falido`.
- `Participant.can_start_operation()` bloqueia operações conforme restrições ativas: leilões, concessões, crédito, papéis/investimentos e compra/venda de ações.
- `GovernanceProcessor` escala estado legal por reincidência de contas atrasadas e multas; `BankProcessor` também pode aplicar restrição de crédito por inadimplência.
- Pagamento total de pendências comuns de governança pode reverter `notificado`/`restrito` para `regular` quando não houver profissional obrigatório faltando; `bloqueado` e `falido` seguem pendentes de fluxo dedicado de acordo/processo.
- `GameState` centraliza a aplicação desses efeitos e a UI já reflete estado legal/restrições em Dashboard, barra inferior, NPCs e painel de Governança.

## Pendências principais

- Criar fluxo completo de infração, aviso, processo, prisão e recurso.
- Criar gestão assistida, administração por profissionais e risco de falência durante restrição/prisão.
- Implementar leilão forçado, execução de garantias e consequências legais avançadas.
- Criar tela dedicada de penalidades/histórico legal.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

# Submódulo 17.4 — Gerentes e gestores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Operação, custos e expansão.

## Estado atual

- **MVP implementado.** Catálogo com 2 níveis de gerente (N1, N2) no CSV.
- Gerente N1 (R$ 5.000/mês) disponível a partir do nível Bronze (2).
- Gerente N2 (R$ 12.000/mês) disponível a partir do nível Prata (3).
- **Gestor Patrimonial** (R$ 6.000/mês, bônus operacional +2) disponível a partir do nível Prata (3).
- **Gestor de Investimentos** (R$ 8.000/mês, bônus de investimento +1) disponível a partir do nível Prata (3).
- Custo mensal integrado ao `monthly_costs` do participante.
- Profissional obrigatório para governança apenas quando algum ativo construído declara `requires_manager=true` no catálogo.
- NPCs contratam gerente automaticamente ao atingir nível Prata.
- NPCs contratam gestor patrimonial quando possuem 3+ ativos.
- `ProfessionalProcessor.has_manager()` disponível para consulta.

## Integrações esperadas

- ✅ Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- ✅ Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- ✅ NPCs contratam automaticamente (Módulo 14).
- ✅ Governança multa ausência de gerente quando há ativo que exige gerente (Módulo 15).
- ✅ Bônus operacional de gestor (+2 leilões) integrado a `Participant.get_operational_limits()`.
- ✅ Bônus de investimento (+1 ações) integrado.
- Pendente: Notificações e Gazeta.
- Pendente: UI de contratação/demissão.

## Pendências

- UI de contratação/demissão.
- Notificações toast.
- Custos debitados automaticamente no ciclo mensal.

## Critério de conclusão

Parcial. Catálogo, contratação, bônus, governança e NPCs implementados. Falta UI e notificações.

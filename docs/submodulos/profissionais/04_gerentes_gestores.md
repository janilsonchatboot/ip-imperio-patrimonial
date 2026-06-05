# Submódulo 17.4 — Gerentes e gestores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Operação, custos e expansão.

## Estado atual

- **MVP implementado.** Catálogo com 3 níveis de gerente (N1, N2, N3), gestor patrimonial e gestor de investimentos no CSV.
- Gerente N1 (R$ 3.500/mês) disponível a partir do nível Bronze (2).
- Gerente N2 (R$ 7.000/mês) disponível a partir do nível Prata (3).
- Gerente N3 (R$ 12.000/mês) disponível a partir do nível Prata (3), para operação estratégica maior.
- **Gestor Patrimonial** (R$ 7.000/mês, bônus operacional +2) disponível a partir do nível Prata (3).
- **Gestor de Investimentos** (R$ 9.500/mês, bônus de investimento +1) disponível a partir do nível Prata (3).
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
- ✅ UI de contratação/demissão via aba **Equipe** da Central de Gestão.

## Pendências

- Notificações toast.
- Dicas e oportunidades geradas pelos gestores.

## Critério de conclusão

Parcial. Catálogo, contratação, bônus, governança, UI de Equipe e NPCs implementados. Faltam dicas/oportunidades e notificações específicas.

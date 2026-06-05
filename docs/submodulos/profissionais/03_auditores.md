# Submódulo 17.3 — Auditores

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Risco, conformidade e governança.

## Estado atual

- **Catálogo presente no CSV** (`professional_types.csv`) com Auditor por R$ 6.000/mês.
- Contratação/demissão já passa pelo fluxo genérico de profissionais via `GameState` e pela aba **Equipe** da Central de Gestão.
- O efeito profundo de auditoria ainda depende da expansão de fiscalização, defesa e redução de risco institucional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Integrar limites, eficiência, governança, leilões e dicas.
- Implementar efeitos específicos em auditoria anual, fiscalização, achados e redução de multa.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

# Submódulo 15.2 — Fiscalização

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Vistorias, auditorias e checagens.

## Estado atual

- Parcial funcional.
- A fiscalização ainda não possui vistoria física no mapa, mas o `GovernanceProcessor` já executa checagens mensais automáticas.
- As checagens atuais cobrem contas atrasadas de meses anteriores, ausência de profissionais obrigatórios e reincidência para escalada de estado legal.
- `AnnualAuditProcessor` executa auditoria anual estrutural, sem mutar estado, consolidando risco por participante, contas pendentes, estado legal, reputação institucional, restrições e achados anuais.
- O payload da auditoria anual é agregado ao evento `year_started` por `AnnualCycleProcessor` para futura UI, Gazeta e notificações institucionais.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar vistorias por órgão físico no mapa.
- Expandir auditoria anual para multas, defesa, acordos e processo.
- Criar casos de fiscalização com prazo, defesa, acordo e processo.
- Integrar fiscalização com Gazeta, notificações institucionais e concessões reguladas.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

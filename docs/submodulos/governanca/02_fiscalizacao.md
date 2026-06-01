# Submódulo 15.2 — Fiscalização

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Vistorias, auditorias e checagens.

## Estado atual

- Parcial funcional.
- A fiscalização ainda não possui vistoria física no mapa, mas o `GovernanceProcessor` já executa checagens mensais automáticas.
- As checagens atuais cobrem contas atrasadas de meses anteriores, ausência de profissionais obrigatórios e reincidência para escalada de estado legal.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar vistorias e auditorias por órgão físico no mapa.
- Criar casos de fiscalização com prazo, defesa, acordo e processo.
- Integrar fiscalização com Gazeta, notificações institucionais e concessões reguladas.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

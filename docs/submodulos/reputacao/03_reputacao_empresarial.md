# Submódulo 19.3 — Reputação empresarial

Módulo pai: 19 — Reputação e Relacionamentos Institucionais
Referência: Documento mestre seção 22.

## Objetivo

Confiança de mercado, operação e crédito.

## Estado atual

- Parcial funcional.
- `Participant.adjust_reputation("business", valor)` altera reputação empresarial e pode bloquear crédito quando cai abaixo de -60.
- O `BankProcessor` usa reputação empresarial como componente do score de crédito.
- Recuperação empresarial pode remover o bloqueio de crédito quando o estado legal permite.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar eventos de mercado, parceria, inadimplência e qualidade operacional.
- Integrar reputação empresarial com investidores, papéis e confiança de fornecedores.
- Criar histórico e UI dedicada de reputação empresarial.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

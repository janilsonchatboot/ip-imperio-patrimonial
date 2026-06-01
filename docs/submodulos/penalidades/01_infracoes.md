# Submódulo 16.1 — Infrações

Módulo pai: 16 — Penalidades, Prisão e Gestão Assistida
Referência: Documento mestre seção 19.

## Objetivo

Ações irregulares e obrigações descumpridas.

## Estado atual

- Parcial funcional.
- Infrações financeiras simples já surgem de contas pendentes de meses anteriores, processadas pelo `GovernanceProcessor`.
- A ausência de profissionais obrigatórios também gera penalidade financeira.
- Inadimplência bancária pode gerar restrição de crédito pelo `BankProcessor`.
- Infrações narrativas, criminais, contratuais e processuais ainda não existem.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar tipos completos de infração, severidade, reincidência e prova.
- Criar avisos formais, processo, prisão e recurso.
- Integrar infrações com Gazeta, NPCs, títulos, concessões e histórico.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

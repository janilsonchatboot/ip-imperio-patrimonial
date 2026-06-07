# Submódulo 10.4 — Internet/telecom

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Conectividade e impacto em negócios modernos.

## Estado atual

- Parcial funcional.
- `UtilityServiceProcessor` calcula carga de telecom a partir de prédios, moradores, negócios, empregos e demanda regional.
- Conecta IP / `CONE3` usa essa carga no mercado dinâmico e nas concessões de telecom.
- A regra territorial inicial faz telecom atuar em 3 bairros por área de cobertura.
- A leitura já estima tarifa, custo, margem, risco de falha e pressão de fiscalização.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Abrir a conta agregada em telecom separado por ativo.
- Evoluir a cobertura por bairro para rede física por lote/concessionária.
- Criar novas companhias/papéis de telecom conforme novos blocos de bairros forem desbloqueados.
- Transformar fiscalização e falhas de conectividade em eventos, multas e exigências de investimento.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

# Submódulo 10.1 — Energia

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Consumo elétrico, fornecimento e concessionária.

## Estado atual

- Parcial funcional.
- `UtilityServiceProcessor` calcula carga elétrica a partir de prédios, moradores, negócios, empregos e demanda regional.
- A Energia Imperial / `ENIP3` usa essa carga no mercado dinâmico e nas concessões de energia.
- A regra territorial inicial faz a concessionária/papel de energia atuar em 2 bairros por área de cobertura.
- A leitura já estima tarifa, custo, margem, risco de falha e pressão de fiscalização.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Abrir a conta agregada em consumo elétrico separado por ativo.
- Evoluir a cobertura por bairro para rede física por lote/concessionária.
- Criar novas companhias/papéis de energia conforme novos blocos de bairros forem desbloqueados.
- Transformar fiscalização e falhas de energia em eventos, multas e exigências de investimento.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

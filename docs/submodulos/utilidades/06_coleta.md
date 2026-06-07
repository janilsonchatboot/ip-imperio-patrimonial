# Submódulo 10.6 — Coleta

Módulo pai: 10 — Utilidades e Serviços Essenciais
Referência: Documento mestre seção 13.

## Objetivo

Coleta de resíduos e impacto em reputação/risco.

## Estado atual

- Parcial funcional.
- `UtilityServiceProcessor` calcula carga de coleta a partir de prédios, moradores, negócios, turismo e demanda regional.
- Coleta Real / `COLE3` usa essa carga no mercado dinâmico e nas concessões de coleta.
- A regra territorial inicial faz coleta atuar em 2 bairros por área de cobertura.
- A leitura já estima tarifa, custo, margem, risco de falha e pressão de fiscalização.
- Já há decisão de design: utilidades são ativos estratégicos raros, caros e poderosos.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Abrir a conta agregada em coleta separado por ativo.
- Evoluir a cobertura por bairro para rede física por lote/concessionária.
- Criar novas companhias/papéis de coleta conforme novos blocos de bairros forem desbloqueados.
- Transformar fiscalização e falhas de coleta em eventos, reputação regional e exigências de investimento.
- Integrar infraestrutura com governança, leilões e NPC concessionário.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

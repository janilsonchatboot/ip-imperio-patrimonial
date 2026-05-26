# Submódulo 5.2 — Obra em andamento

Módulo pai: 5 — Estados Visuais dos Ativos
Referência: Documento mestre seção 8.5 e módulo oficial 5.

## Objetivo

Estado visual temporário entre início e conclusão da construção.

## Estado atual

- Parcial.
- O mapa já diferencia lote disponível, selecionado e comprado.
- `visual_state = obra_em_andamento` já é persistido quando `start_construction_on_lot()` inicia uma obra.
- Construções planejadas são representadas por geometria procedural simples durante a obra.
- A altura procedural da construção cresce conforme o progresso.
- O texto do lote mostra dias restantes e percentual de progresso.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Melhorar visual de obra com andaime/ícone dedicado.
- Integrar atraso de obra com caixa, profissionais, infraestrutura e notificações.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

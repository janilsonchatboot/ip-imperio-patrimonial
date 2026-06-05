# Submódulo 17.2 — Advogados

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Processos, acordos, prisão e concessões.

## Estado atual

- **Catálogo presente no CSV** (`professional_types.csv`) com 2 níveis de advogado.
- Advogado N1 custa R$ 3.000/mês e Advogado N2 custa R$ 9.000/mês, alinhados à régua de retainer jurídico por porte.
- Contratação/demissão já passa pelo fluxo genérico de profissionais via `GameState` e pela aba **Equipe** da Central de Gestão.
- Efeitos jurídicos profundos ainda dependem da expansão de processos, acordos e concessões.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Integrar limites, eficiência, governança, leilões e dicas.
- Implementar efeitos específicos em processos, acordos, bloqueios e perda/defesa de concessões.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

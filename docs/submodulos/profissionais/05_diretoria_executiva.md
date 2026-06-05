# Submódulo 17.5 — Diretoria executiva

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Gestão avançada de conglomerados.

## Estado atual

- **Catálogo presente no CSV** (`professional_types.csv`) com Diretor Executivo por R$ 16.000/mês.
- Contratação/demissão já passa pelo fluxo genérico de profissionais via `GameState` e pela aba **Equipe** da Central de Gestão.
- O efeito profundo de diretoria ainda depende da expansão de conglomerados, falência, delegação operacional e continuidade durante bloqueios/prisão.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Integrar limites, eficiência, governança, leilões e dicas.
- Implementar efeitos específicos para conglomerados, sucessão, delegação e proteção operacional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

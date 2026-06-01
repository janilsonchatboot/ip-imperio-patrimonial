# Submódulo 17.5 — Diretoria executiva

Módulo pai: 17 — Profissionais, Habilidades e Educação
Referência: Documento mestre seção 20.

## Objetivo

Gestão avançada de conglomerados.

## Estado atual

- **Catálogo presente no CSV** (`professional_types.csv`) com 2 cargos de diretoria executiva.
- Ainda sem ativação: não é possível contratar diretoria via `GameState`.
- Participantes possuem campo `professionals` funcional, mas diretoria não está no fluxo de contratação.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar catálogo de profissionais.
- Criar contratação, salário, nível, bônus e demissão.
- Integrar limites, eficiência, governança, leilões e dicas.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

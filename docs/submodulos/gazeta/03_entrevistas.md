# Submódulo 20.3 — Entrevistas

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Falas de NPCs, autoridades e jogador.

## Regras oficiais

- Entrevistas e falas públicas dão voz a NPCs, autoridades e jogador.
- NPCs podem provocar o jogador, comemorar vitórias, agradecer parceiros, atacar rivais, comentar mercado e reforçar personalidade.
- Falas públicas devem aparecer principalmente após vitória em leilão, conquista de título, grande compra, rivalidade direta, falência de adversário, parceria relevante ou inauguração importante.
- No MVP, entrevistas complexas ficam fora do escopo; podem começar como fala curta vinculada a notícia.
- Pós-MVP pode usar Dialogue Manager para variações por personalidade.

## Estado atual

- Não implementado como sistema ativo.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.
- Regras consolidadas em `docs/regras/regras_gazeta.md`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade NewsItem e fila de notícias.
- Criar gatilhos por eventos de leilão, compra, título, prisão, falência e parceria.
- Criar falas por personalidade de NPC.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

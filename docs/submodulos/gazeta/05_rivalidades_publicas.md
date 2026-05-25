# Submódulo 20.5 — Rivalidades públicas

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Provocações e respostas visíveis.

## Regras oficiais

- A Gazeta transforma rivalidade em narrativa pública.
- Rivalidade pode aparecer após leilões disputados, compra de ativo estratégico, ultrapassagem de patrimônio, conquista de título, falência de adversário ou disputa regional.
- NPC rival pode provocar, ironizar ou comentar vitória.
- NPC parceiro pode agradecer, reconhecer cooperação ou comentar parceria.
- Rivalidade não permite trapaça: a notícia reflete eventos reais do sistema.

## Estado atual

- Não implementado como sistema ativo.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.
- Regras consolidadas em `docs/regras/regras_gazeta.md` e `docs/modulos/npcs.md`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar entidade NewsItem e fila de notícias.
- Criar gatilhos por eventos de leilão, compra, título, prisão, falência e parceria.
- Criar modelos de provocação por personalidade de NPC.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

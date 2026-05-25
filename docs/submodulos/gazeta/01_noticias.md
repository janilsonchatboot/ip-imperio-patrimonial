# Submódulo 20.1 — Notícias

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Registros curtos de eventos relevantes.

## Regras oficiais

- Notícias são publicações objetivas e curtas.
- Devem cobrir eventos da cidade, leilões, economia, avisos públicos, mudanças regionais, concessões, inaugurações, falências e alertas.
- No MVP, notícia deve ser gerada automaticamente por eventos relevantes.
- Notícia comum deve informar o que aconteceu, onde, quem participou e qual o efeito básico.
- Eventos repetitivos devem ser filtrados para não cansar o jogador.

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
- Criar gatilhos por eventos de leilão, construção, compra, título, multa, falência e parceria.
- Criar modelos curtos de manchete e texto.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

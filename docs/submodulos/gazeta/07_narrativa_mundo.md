# Submódulo 20.7 — Narrativa do mundo

Módulo pai: 20 — Jornal / Gazeta Patrimonial
Referência: Documento mestre seção 23.

## Objetivo

Continuidade narrativa do Império Patrimonial.

## Regras oficiais

- A Gazeta deve ajudar a cidade parecer viva.
- Deve transformar dados sistêmicos em leitura pública: crescimento, crise, valorização, degradação, turismo, rivalidades e decisões institucionais.
- A narrativa não deve substituir regra: ela comunica consequência real já ocorrida ou sinaliza oportunidade/risco.
- No MVP, a narrativa deve ser curta e automática.
- No pós-MVP, pode ter matérias especiais, séries de eventos, entrevistas e variações textuais.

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
- Criar regra de histórico e repetição mínima.
- Criar painel/UI da Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

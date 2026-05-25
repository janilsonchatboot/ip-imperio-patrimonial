# Submódulo 13.3 — Leilão forçado

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Execução por dívida, multa, falência ou penalidade.

## Regras oficiais

- Leilão forçado nasce de dívida, multa, falência, má gestão, execução de garantia ou penalidade institucional.
- O lance inicial sugerido é cerca de 50% do valor real do ativo.
- A disputa pode elevar o preço ao valor justo ou acima dele.
- Credores, multas e dívidas devem ser pagos conforme prioridade definida pelo módulo de governança/bancos.
- Ativo executado pode virar oportunidade para jogador ou NPC, mas ativos bons devem atrair disputa forte.
- Entrada de ativo relevante em leilão forçado pode afetar papéis, reputação, Gazeta e degradação regional.

## Estado atual

- Não implementado como sistema ativo.
- Limites operacionais de leilão já existem no módulo de participantes.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar origem de execução por dívida, multa, falência e garantia.
- Criar avaliação de valor real e lance inicial de execução.
- Criar liquidação com prioridade de pagamento.
- Integrar NPCs, reputação, governança, bancos, papéis, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

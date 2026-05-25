# Submódulo 4.7 — Negociação privada

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Ofertas diretas, propostas de NPCs e mercado secundário privado.

## Regras oficiais

- Ativo privado pode ser vendido diretamente pelo preço cheio pedido.
- Oferta abaixo do preço pedido pode abrir disputa privada.
- NPCs ou jogadores podem cobrir a oferta.
- Relação com NPCs pode reduzir ou aumentar chance de disputa.
- Rivalidade pode fazer NPC cobrir lance para bloquear oportunidade.
- Parceria pode fazer NPC evitar disputa ou cooperar.
- A negociação privada deve respeitar caixa, propriedade, limites e estado legal.
- Se uma disputa privada tiver prazo encerrado, o ativo não é transferido automaticamente ao maior ofertante.
- A melhor oferta fica aguardando aceite ou recusa do vendedor.

## Estado atual

- Parcial.
- O protótipo já permite compra de lote, construção de Casa Simples e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar preço pedido, oferta e aceite.
- Criar abertura de disputa privada quando houver oferta abaixo.
- Criar decisão explícita do vendedor após encerramento da disputa privada.
- Integrar NPCs, rivalidade, parceria, Gazeta e notificações.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

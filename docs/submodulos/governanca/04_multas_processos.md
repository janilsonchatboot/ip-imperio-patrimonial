# Submódulo 15.4 — Multas e processos

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Sanções financeiras e casos legais.

## Estado atual

- Parcial funcional.
- Multas por contas atrasadas já são calculadas mensalmente com taxa configurada em `governance_rules.csv`.
- Ausência de profissional obrigatório já gera multa base mais valor por profissional faltante.
- Processos formais ainda não existem; a consequência atual é financeira, reputacional e de escalada de estado legal.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar processo formal, defesa, acordo, execução e recurso.
- Persistir histórico detalhado de multas/processos por participante.
- Integrar processos com leilões forçados, Gazeta e UI dedicada.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

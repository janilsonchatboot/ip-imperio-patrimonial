# Contexto para IA — IP: Império Patrimonial

Este arquivo orienta qualquer IA usada no projeto, incluindo GitHub Copilot, Codex e ChatGPT.

## Fonte principal

A fonte principal do projeto é:

`01_documentacao/DOCUMENTACAO_MESTRE_IP.md`

## Documento de apoio

O arquivo abaixo contém histórico, refinamentos e decisões anteriores:

`01_documentacao/PLANEJAMENTO_IP.md`

## Módulos oficiais

A implementação deve seguir os módulos oficiais definidos em:

`11_modulos/MODULOS_OFICIAIS_IP.md`

Esta é a taxonomia única vigente: 24 módulos oficiais.

Arquivos de apoio organizados:

- `11_modulos/ARVORE_DE_MODULOS.md`
- `11_modulos/REGRAS_GERAIS.md`
- `01_documentacao/REGRAS_GERAIS_IP.md`
- `docs/modulos/_index.md`
- `docs/submodulos/_index.md`
- `docs/regras/_index.md`
- `docs/status_modulos_implementacao.md`

## Regra de prioridade

Em caso de conflito entre arquivos, seguir esta ordem:

1. `DOCUMENTACAO_MESTRE_IP.md`
2. `MODULOS_OFICIAIS_IP.md`
3. `PLANEJAMENTO_IP.md`
4. Código atual do projeto

Observação: para contagem e nomes de módulos, `MODULOS_OFICIAIS_IP.md` prevalece sobre listas antigas de 20 ou 23 módulos.

## Estado atual do projeto

O projeto está em Godot 4.6.3 com GDScript.

Já existe um protótipo funcional com:

- mapa 3D simples com lotes ligados a bairro, classe, vocação, zona e tipo de lote;
- lotes clicáveis;
- seleção de terreno;
- compra de terreno;
- HUD principal;
- caixa;
- patrimônio;
- data;
- construção de Casa Simples;
- renda mensal;
- avanço de dias e meses;
- núcleo separado em `calendar.gd`, `economy_processor.gd`, `event_bus.gd` e `persistence.gd`;
- entidade-base de participante em `scripts/participants/participant.gd`;
- jogador como entidade real em `GameState.player`;
- coleção inicial de 12 NPCs em `GameState.npcs`;
- save/load de participantes;
- extrato financeiro básico;
- regras iniciais de nível, limites, reputação, estado legal e bloqueio de operações;
- dados estruturados de NPCs em `data/npcs/` e no espelho do projeto Godot.

## NPCs e participantes

O módulo 2 guarda os dados comuns de participante: jogador/NPC, caixa, patrimônio, renda, nível, reputação, ativos, dívidas, profissionais, extrato financeiro, restrições e estado legal.

O módulo 14 guarda o comportamento específico de NPC: personalidade, eficiência, rivalidade, parceria, falas públicas, falência e substituição.

NPCs e jogador devem seguir as mesmas regras-base. Personalidade e eficiência alteram decisão, prioridade, timing e risco, mas não criam dinheiro mágico nem permitem ignorar limites do jogo.

Fontes atuais:

- `docs/modulos/participantes.md`
- `docs/modulos/mapa.md`
- `docs/submodulos/mapa/_index.md`
- `docs/modulos/npcs.md`
- `docs/submodulos/npcs/_index.md`
- `data/npcs/personalities.json`
- `data/npcs/personality_efficiencies.json`
- `data/npcs/relationship_rules.json`
- `data/participants/progression_rules.json`

## Diretrizes para implementação

- Não inventar sistemas fora da documentação sem registrar.
- Consultar `01_documentacao/REGRAS_GERAIS_IP.md` quando a tarefa envolver regras transversais como leilões, NPCs, turismo, governança, profissionais, precificação ou utilidades.
- Implementar uma mudança por vez.
- Preservar a arquitetura modular.
- Priorizar o MVP jogável.
- Usar dados externos em JSON/CSV quando fizer sentido.
- Evitar assets externos pesados no início.
- Usar formas simples/procedurais enquanto o jogo estiver em protótipo.
- Manter jogador e NPCs sob regras-base semelhantes.
- Sempre considerar integração com tempo, caixa, patrimônio, notificações e módulos futuros.

## MVP prioritário

Priorizar primeiro:

1. mapa;
2. regiões;
3. terrenos;
4. compra;
5. construção;
6. renda;
7. custos;
8. população básica;
9. demanda básica;
10. NPCs simples;
11. leilão público simples;
12. notificações básicas;
13. governança básica;
14. Gazeta simples.

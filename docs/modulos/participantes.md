# Módulo: Participantes, Jogador e Progressão

Responsabilidades:

- Dados do jogador e NPCs: caixa, renda, patrimônio, reputação e títulos.
- Limites operacionais por nível e submódulos de progressão.
- Integração com contratação de profissionais.

## Submódulos oficiais

| # | Submódulo | Status | Documentação |
|---:|---|---|---|
| 1 | Perfil do jogador | Parcial | [Abrir](../submodulos/participantes/01_perfil_jogador.md) |
| 2 | Perfil dos NPCs | Parcial | [Abrir](../submodulos/participantes/02_perfil_npcs.md) |
| 3 | Caixa e fluxo financeiro | Parcial | [Abrir](../submodulos/participantes/03_caixa_fluxo_financeiro.md) |
| 4 | Patrimônio líquido | Parcial | [Abrir](../submodulos/participantes/04_patrimonio_liquido.md) |
| 5 | Renda líquida mensal | Parcial | [Abrir](../submodulos/participantes/05_renda_liquida_mensal.md) |
| 6 | Níveis de progressão | Parcial | [Abrir](../submodulos/participantes/06_niveis_progressao.md) |
| 7 | Limites operacionais | Parcial | [Abrir](../submodulos/participantes/07_limites_operacionais.md) |
| 8 | Estado legal e reputacional | Parcial | [Abrir](../submodulos/participantes/08_estado_legal_reputacional.md) |

## Implementação atual

- `scripts/participants/participant.gd` define a entidade-base de participante e regras iniciais de progressão/limites.
- `GameState.player` é a entidade real do jogador.
- `GameState.npcs` mantém a coleção inicial de 12 NPCs vivos, cada um com `personality_id`.
- Cada um dos 12 NPCs iniciais possui `color_hex` único para identificação visual em lotes e negócios.
- Os campos antigos `player_cash`, `player_net_worth` e `player_monthly_income` continuam como ponte de compatibilidade para UI/testes.
- Caixa, patrimônio e renda mensal já aparecem no HUD.
- Save/load persiste jogador e NPCs.
- Patrimônio e renda mensal já podem ser derivados de ativos, dívidas, custos e receitas registradas no participante.
- Extrato financeiro básico registra movimentações de caixa com origem e ativo relacionado quando informado.
- O fechamento mensal também processa renda mensal dos NPCs vivos.
- Existem regras iniciais de reputação, estado legal, restrições e bloqueio de operações.
- Limites operacionais já consideram nível, profissionais, reputação institucional e estado legal.
- A tabela estruturada inicial de progressão fica em `data/participants/progression_rules.json` e no espelho do projeto Godot.

## Feito nesta rodada

- Jogador consolidado como entidade real em `GameState.player`, mantendo campos antigos como ponte de compatibilidade.
- Coleção inicial de 12 NPCs vivos criada em `GameState.npcs`, com 12 `personality_id` únicos alinhados ao Módulo 14.
- Identidade visual dos 12 NPCs adicionada via `color_hex`, preservada em save/load.
- Save/load passou a persistir jogador, NPCs e snapshot de participantes.
- Participante ganhou ativos, dívidas, profissionais, extrato financeiro, reputação, estado legal e restrições.
- Patrimônio e renda mensal passaram a ser recalculados por caixa, ativos, dívidas, receitas, custos e profissionais.
- Compra de terreno e construção passaram a registrar ativos do jogador.
- Extrato financeiro passou a registrar origem (`source_module`) e ativo relacionado (`asset_id`) quando informado.
- Fechamento mensal passou a processar a renda dos NPCs vivos.
- Profissionais já podem aplicar bônus operacionais e de investimento quando presentes no participante.
- Estado legal e reputação ganharam efeitos iniciais de bloqueio.
- `Participant.can_start_operation()` passou a retornar permissão e motivo de bloqueio para leilões, papéis, concessões e crédito.
- Leilões, concessões, compra de papéis e o fluxo de empréstimo/financiamento já consultam `Participant.can_start_operation()` antes de aplicar a operação.
- Tabela estruturada de progressão e limites criada em `data/participants/progression_rules.json`.
- Testes de participantes ampliados para cobrir NPCs iniciais, IDs de personalidade, finanças derivadas, limites, profissionais, reputação e bloqueios.

## Pendências

- Trocar a UI para consumir diretamente `GameState.player` quando fizer sentido.
- Criar ações reais de NPCs no mundo: comprar terreno, construir, investir, disputar, endividar, vender e falir.
- Criar motor de decisão dos NPCs usando o Módulo 14 como comportamento e o Módulo 2 como estado econômico.
- Expandir reputação funcional, restrições legais e penalidades com integração aos módulos de Governança, Penalidades e Reputação.
- Criar UI de contratação de profissionais e catálogo de profissionais.
- Exibir motivos de bloqueio operacional nas telas finais de leilões, investimentos, concessões e crédito.
- Remover gradualmente os ajustes manuais de patrimônio e renda quando todo portfólio estiver persistido em ativos reais.
- Criar tela/filtros de extrato financeiro.
- Integrar transições automáticas de estado legal com multas, notificações, reincidência, prisão, gestão assistida e falência.
- Persistir e restaurar estado completo do mapa/ativos para que os participantes mantenham portfólio jogável entre saves.

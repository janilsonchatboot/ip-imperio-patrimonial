---
tipo: indice_submodulo
status: vigente
projeto: IP — Império Patrimonial
modulo: 13
modulo_nome: Leilões Públicos, Privados e Mercado Secundário
documento_normativo: true

---

# Submódulos — Módulo 13 — Leilões Públicos, Privados e Mercado Secundário

Este índice organiza a documentação do **Módulo 13 — Leilões Públicos, Privados e Mercado Secundário** conforme [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]] e [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]].

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[PAINEL_IP|PAINEL_IP]]

## Módulo pai

- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]

## Regras relacionadas

- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]

## Módulos relacionados

- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]
- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais, Habilidades e Educação]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Responsabilidade do módulo

Controlar:

- leilões públicos;
- leilões privados;
- leilões forçados;
- leilões de concessões;
- lances;
- prazos;
- vencedores;
- oportunidades;
- consultores;
- mercado secundário.

O Módulo 13 deve manter coerência com as regras de participantes, caixa, limites operacionais, reputação, governança, NPCs, profissionais e notificações.

---

# Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Leilão público imperial | [[docs/submodulos/leiloes/01_leilao_publico_imperial|01 — Leilão público imperial]] |
| 2 | Leilão privado | [[docs/submodulos/leiloes/02_leilao_privado|02 — Leilão privado]] |
| 3 | Leilão forçado | [[docs/submodulos/leiloes/03_leilao_forcado|03 — Leilão forçado]] |
| 4 | Leilão de concessões | [[docs/submodulos/leiloes/04_leilao_concessoes|04 — Leilão de concessões]] |
| 5 | Lances, prazos e vencedor | [[docs/submodulos/leiloes/05_lances_prazos_vencedor|05 — Lances, prazos e vencedor]] |
| 6 | Oportunidades e consultores | [[docs/submodulos/leiloes/06_oportunidades_consultores|06 — Oportunidades e consultores]] |
| 7 | Mercado secundário | [[docs/submodulos/leiloes/07_mercado_secundario|07 — Mercado secundário]] |

---

# Implementação atual

Status: **parcial**.

## Já implementado

- `GameState.auctions` já persiste leilões no snapshot.
- `AuctionProcessor` é o domínio principal do leilão público imperial: snapshots, consulta por lote, contagem por participante, criação, lance mínimo, aplicação de lance, prazos e fechamento com/sem vencedor.
- `GameState` permanece como fachada para validar participante, caixa, limite operacional, liquidação financeira, eventos, mapa e integração com NPCs/UI.
- Leilão público imperial de terrenos já possui:
- abertura;
- lances;
- validação de caixa;
- validação de limite;
- prazo por classe;
- encerramento automático diário;
- liquidação.
- NPCs já podem:
- iniciar leilão público;
- cobrir lances;
- vencer;
- receber lotes de forma simples conforme caixa, limite, personalidade e localização.
- O painel do lote já permite:
- abrir leilão;
- dar lance mínimo;
- receber cobertura simples de NPCs;
- finalizar manualmente.
- Leilão comum não exige reputação limpa.
- Concessões e leilões institucionais continuam dependentes de reputação institucional.
- Cobertura GUT inclui fluxo completo pelo `GameState` e teste direto de transições do `AuctionProcessor`.

## Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd|lot_info_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Regra consolidada

Terrenos públicos pertencem ao **Império** e só podem ser adquiridos por **leilão público imperial**.

Depois da primeira venda, viram ativos privados e podem ser negociados diretamente ou por disputa privada.

Limites de leilão são por nível, separados entre compra e venda, e podem ser ampliados por profissionais.

NPCs seguem os mesmos limites do jogador.

## Regras centrais

- Terreno público → leilão público imperial.
- Terreno privado → venda direta, oferta privada ou disputa privada.
- Oferta abaixo do preço pedido → pode abrir leilão privado.
- Leilão privado encerrado → melhor oferta aguarda decisão do vendedor.
- Leilão forçado → usado em inadimplência, falência, execução ou penalidade.
- Concessões → exigem reputação institucional e governança limpa.
- Jogador e NPCs usam regras-base semelhantes.
- Personalidade de NPC altera prioridade, risco e timing, mas não ignora regras.

---

# Pendências macro

- Criar painel dedicado de leilões.
- Tornar prazos configuráveis por tipo de leilão.
- Tornar incrementos configuráveis por tipo de leilão.
- Criar leilão privado.
- Criar leilão forçado.
- Criar leilões de concessões temporárias.
- Evoluir lances de NPCs com:
- rivalidade;
- parceria;
- reputação institucional;
- governança;
- perfil de risco;
- caixa disponível;
- interesse estratégico.
- Integrar leilões com:
- [[docs/modulos/notificacoes|Notificações]];
- [[docs/modulos/gazeta|Gazeta Patrimonial]];
- [[docs/modulos/profissionais|Profissionais]];
- [[docs/modulos/governanca|Governança]];
- [[docs/modulos/bancos_credito|Bancos e Crédito]].

---

# Próximas etapas recomendadas

1. Separar regras de leilão privado, forçado e concessões sobre a base do `AuctionProcessor`.
2. Criar painel dedicado `AuctionsPanel`.
3. Criar dados de balanceamento para prazos, incrementos e tipos de leilão.
4. Criar testes GUT específicos para:
- abertura de leilão;
- lance válido;
- lance inválido por caixa;
- limite operacional;
- encerramento automático;
- vitória do jogador;
- vitória do NPC;
- leilão sem lances;
- leilão privado aguardando decisão do vendedor.

---

# Status

- Leilão público imperial: **parcial funcional**.
- Leilão privado: **pendente**.
- Leilão forçado: **pendente**.
- Leilão de concessões: **pendente**.
- Mercado secundário: **pendente**.
- Painel dedicado de leilões: **pendente**.

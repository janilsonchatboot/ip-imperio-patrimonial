---
tipo: modulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 14
modulo_nome: NPCs, Personalidades e Estratégias
documento_normativo: true
implementacao: parcial_funcional
---

# Módulo 14 — NPCs, Personalidades e Estratégias

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/submodulos/npcs/_index|Submódulos — Módulo 14]]
- [[docs/regras/_index|Índice de Regras]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]
- [[PAINEL_IP|PAINEL_IP]]

---

# Responsabilidade

Controlar competidores, personalidades, estratégias, decisões, evolução, rivalidades, parcerias, falas públicas, falência e substituição de NPCs.

O Módulo 14 deve:

- criar e manter NPCs concorrentes;
- aplicar personalidades;
- aplicar eficiência por perfil;
- orientar decisões de compra, construção, leilão e crédito;
- permitir competição patrimonial contra o jogador;
- permitir rivalidade e parceria;
- integrar NPCs com Gazeta, leilões, bancos, governança, profissionais e reputação;
- permitir falência e substituição futura;
- manter NPCs sob as mesmas regras-base do jogador.

---

# Objetivo

Criar competidores capazes de disputar patrimônio, território, negócios, reputação, concessões e oportunidades econômicas com o jogador.

NPCs não devem ser apenas personagens decorativos.

Eles devem funcionar como agentes econômicos com:

- caixa;
- patrimônio;
- renda;
- ativos;
- personalidade;
- estratégia;
- tolerância a risco;
- reputação;
- rivalidade;
- possibilidade de parceria;
- capacidade de evoluir;
- possibilidade de quebrar;
- participação em leilões;
- participação em ciclos econômicos.
- cor visual própria para identificação de seus lotes e negócios no mapa.

## Implementação atual

- `NpcDecisionProcessor` concentra decisões de NPC: compra/construção, entrada em leilão, cobertura de lances, aceleração paga de obras, pagamento de contas e contratação estratégica.
- A cobertura de lances em leilões usa `NpcDecisionProcessor.select_auction_bid_candidate()`, considerando caixa, teto de lance por personalidade, classe/vocação do lote e limite operacional; ela não é disparada automaticamente pelo painel do lote quando o jogador apenas abre ou lança em um leilão.
- Rivalidade e parceria já entram na decisão de cobertura de lance: rival declarado/competitivo recebe mais prioridade e mais pressão de lance quando cobre lance direto do jogador; parceiro/aliado reduz agressividade contra o jogador, mas ainda respeita incremento mínimo, caixa, limite operacional e teto econômico.
- `NpcAuctionExecutor.execute_auction_bid_rounds()` executa as rodadas de disputa por NPC via fachada pública do `GameState`, sem alterar diretamente o estado interno.
- `GameState.process_npc_auction_bids()` permanece como fachada: consulta estado, resolve o objeto do leilão, chama o executor de NPC e emite evento.
- `NpcRelationshipProcessor` aplica eventos de relação jogador/NPC, atualiza `relationship_with_player`, mantém `relationship_event_memory` e permite que o `GameState` registre rivalidade/parceria por eventos.
- Fechamentos de leilões disputados entre jogador e NPC já atualizam relação e emitem `npc_relationship_updated`.

---

# Regras relacionadas

- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_gazeta|Regras da Gazeta]]
- [[docs/regras/regras_populacao_demanda|Regras de População e Demanda]]

---

# Módulos relacionados

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]
- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação Regional e Localização]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/investimentos|Módulo 12 — Investimentos, Papéis e Dividendos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]
- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais, Habilidades e Educação]]
- [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia, Instituições Sociais e Títulos]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Submódulos relacionados

- [[docs/submodulos/npcs/_index|Índice de Submódulos — NPCs]]
- [[docs/submodulos/npcs/01_perfis_npc|14.1 — Perfis de NPC]]
- [[docs/submodulos/npcs/02_personalidades|14.2 — Personalidades]]
- [[docs/submodulos/npcs/03_eficiencia_por_perfil|14.3 — Eficiência por Perfil]]
- [[docs/submodulos/npcs/04_compra_construcao|14.4 — Compra e Construção]]
- [[docs/submodulos/npcs/05_disputa_leiloes|14.5 — Disputa de Leilões]]
- [[docs/submodulos/npcs/06_rivalidade|14.6 — Rivalidade]]
- [[docs/submodulos/npcs/07_parcerias|14.7 — Parcerias]]
- [[docs/submodulos/npcs/08_falencia_substituicao|14.8 — Falência e Substituição]]

---

# Personalidades relacionadas

- [[docs/submodulos/npcs/personalidades/01_imobiliario_patrimonialista|01 — Imobiliário / Patrimonialista]]
- [[docs/submodulos/npcs/personalidades/02_investidor|02 — Investidor]]
- [[docs/submodulos/npcs/personalidades/03_filantropo|03 — Filantropo]]
- [[docs/submodulos/npcs/personalidades/04_empresarial|04 — Empresarial]]
- [[docs/submodulos/npcs/personalidades/05_institucional|05 — Institucional]]
- [[docs/submodulos/npcs/personalidades/06_agressivo_leiloes|06 — Agressivo em Leilões]]
- [[docs/submodulos/npcs/personalidades/07_conservador|07 — Conservador]]
- [[docs/submodulos/npcs/personalidades/08_especulador|08 — Especulador]]
- [[docs/submodulos/npcs/personalidades/09_gestor_organizado|09 — Gestor Organizado]]
- [[docs/submodulos/npcs/personalidades/10_problematico_legal|10 — Problemático / Legalmente Arriscado]]
- [[docs/submodulos/npcs/personalidades/11_turistico_hoteleiro|11 — Turístico / Hoteleiro]]
- [[docs/submodulos/npcs/personalidades/12_concessionario_infraestrutura|12 — Concessionário / Infraestrutura Essencial]]

---

# Estado atual

Status geral: **parcial funcional**.

O projeto já possui uma base funcional de NPCs no MVP.

Atualmente:

- `data/npcs/initial_npcs.json` registra os 12 NPCs planejados com `personality_id` e caixa inicial;
- `scripts/npcs/npc_catalog.gd` carrega o catálogo inicial, cria participantes NPC e define progressão de ativação por nível do jogador;
- `GameState.npcs` mantém apenas NPCs ativos em runtime, sem hardcode de elenco inicial;
- o jogo começa com 3 NPCs ativos; ao subir de nível, libera 6 no Bronze, 9 na Prata e 12 no Ouro;
- o primeiro NPC de ciclo MVP é Antônio Valença (`npc_001`);
- Antônio Valença usa perfil `imobiliario_patrimonialista` como molde funcional inicial;
- `NpcDecisionProcessor.plan_simple_monthly_actions()` planeja decisões simples por ciclo sem alterar estado;
- `NpcActionExecutor.execute_simple_monthly_action_plans()` executa os planos aprovados via fachada pública do `GameState`;
- `GameState.process_npc_simple_actions()` coordena plano, execução e emissão de evento;
- NPCs podem escolher lote público disponível;
- NPCs podem abrir leilão público imperial;
- NPCs podem dar lance respeitando caixa, limite operacional e teto de lance; quando iniciam um leilão próprio, entram pelo lance mínimo real do leilão, não pelo preço cheio do lote;
- NPCs podem construir em lote privado vazio;
- a pontuação inicial considera:
  - classe do lote;
  - demanda regional;
  - vocação;
  - aderência entre personalidade e categoria da construção;
- NPCs participam do ciclo econômico básico;
- NPCs podem ser processados em cobrança bancária;
- NPCs já registram memória relacional inicial quando disputam leilões contra o jogador;
- NPCs ainda usam rotina de MVP, não IA completa.

Ainda pendente:

- uso estratégico da rivalidade nas decisões;
- parcerias operacionais;
- consórcios para leilões grandes, concessões e projetos de alto custo;
- memória estratégica de eventos consumida por decisões de NPC;
- falas públicas;
- uso estratégico de crédito;
- falência;
- substituição;
- venda de ativos;
- leilões privados;
- concessões;
- reputação dinâmica;
- reação complexa a eventos;
- estratégia avançada por personalidade.

## Nota normativa sobre consórcios

O conceito de consórcio aparece como evolução possível de parcerias, mas não está implementado como regra de jogo ativa.

Até existir contrato/processador próprio, consórcio não deve criar copropriedade automática de lote, hotel, empresa ou concessão. A regra segura para IA e desenvolvimento é:

- parceria = estado relacional positivo;
- negócio compartilhado = participação por investimento, papéis ou vínculo documentado;
- consórcio = pendência pós-MVP que precisa de proposta, aceite, percentuais, divisão de caixa/receita, saída, rompimento e testes.

Casos como jogador comprar papéis de hotel do NPC, NPC comprar papéis de negócio do jogador, ou ambos participarem de vários negócios devem alimentar relação, rivalidade/parceria e Gazeta, mas ainda não transferem controle operacional sem regra específica. Esses casos já podem ser registrados pela API de relação; os gatilhos automáticos para papéis e negócios compartilhados ainda são pendentes.

---

# Separação entre Módulo 2 e Módulo 14

## Módulo 2 — Participantes

O [[docs/modulos/participantes|Módulo 2 — Participantes]] mantém dados comuns de qualquer participante econômico.

Inclui:

- caixa;
- renda;
- patrimônio;
- nível;
- reputação;
- ativos;
- dívidas;
- estado legal;
- contas pendentes;
- transações;
- restrições.

Arquivo relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Módulo 14 — NPCs

O Módulo 14 mantém comportamento específico de NPC.

Inclui:

- personalidade;
- estratégia;
- eficiência por perfil;
- rivalidade;
- parceria;
- falas públicas;
- comportamento em leilões;
- preferência por ativos;
- tolerância a dívida;
- falência e substituição;
- reação a eventos;
- atuação narrativa via Gazeta.

## Regra

O Módulo 2 define **o que um participante é**.

O Módulo 14 define **como um NPC decide e compete**.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/gazeta/gazeta.gd|gazeta.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/population_system.gd|population_system.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Dados relacionados

- [[data/npcs/personalities.json|personalities.json]]
- [[data/npcs/personality_efficiencies.json|personality_efficiencies.json]]
- [[data/npcs/relationship_rules.json|relationship_rules.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/personalities.json|Godot — personalities.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/personality_efficiencies.json|Godot — personality_efficiencies.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/relationship_rules.json|Godot — relationship_rules.json]]
- [[data/participants/progression_rules.json|progression_rules.json]]

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_professionals.gd|test_professionals.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Submódulos de personalidades

| # | Personalidade | Documentação |
|---:|---|---|
| 1 | Imobiliário / Patrimonialista | [[docs/submodulos/npcs/personalidades/01_imobiliario_patrimonialista|Abrir]] |
| 2 | Investidor | [[docs/submodulos/npcs/personalidades/02_investidor|Abrir]] |
| 3 | Filantropo | [[docs/submodulos/npcs/personalidades/03_filantropo|Abrir]] |
| 4 | Empresarial | [[docs/submodulos/npcs/personalidades/04_empresarial|Abrir]] |
| 5 | Institucional | [[docs/submodulos/npcs/personalidades/05_institucional|Abrir]] |
| 6 | Agressivo em leilões | [[docs/submodulos/npcs/personalidades/06_agressivo_leiloes|Abrir]] |
| 7 | Conservador | [[docs/submodulos/npcs/personalidades/07_conservador|Abrir]] |
| 8 | Especulador | [[docs/submodulos/npcs/personalidades/08_especulador|Abrir]] |
| 9 | Gestor organizado | [[docs/submodulos/npcs/personalidades/09_gestor_organizado|Abrir]] |
| 10 | Problemático / legalmente arriscado | [[docs/submodulos/npcs/personalidades/10_problematico_legal|Abrir]] |
| 11 | Turístico / hoteleiro | [[docs/submodulos/npcs/personalidades/11_turistico_hoteleiro|Abrir]] |
| 12 | Concessionário / Infraestrutura Essencial | [[docs/submodulos/npcs/personalidades/12_concessionario_infraestrutura|Abrir]] |

---

# Regras comuns dos NPCs

NPCs e jogador seguem as mesmas regras-base.

NPCs devem respeitar:

- caixa disponível;
- patrimônio;
- limite de leilões;
- limite de papéis;
- impostos;
- reputação;
- profissionais;
- penalidades;
- falência;
- risco institucional;
- dívidas;
- contratos;
- garantias;
- nível;
- regras de governança.

A diferença dos NPCs é a eficiência programada por perfil.

Todos os NPCs devem ser competitivos em várias áreas, mas com força maior no próprio perfil.

NPC que quebrar financeiramente deve sair do jogo futuramente.

Depois da saída, outro NPC pode entrar com novo nome e personalidade aleatória.

O novo NPC não precisa ter o mesmo perfil do anterior.

Ao clicar em ativo de NPC, o jogador deve poder ver futuramente:

- nome;
- perfil principal;
- características;
- relação com o jogador;
- reputação;
- títulos;
- ativos relevantes;
- situação financeira geral.

Relações não são fixas.

Um rival pode virar parceiro.

Um parceiro pode virar rival.

Parcerias podem surgir por:

- participação nos mesmos negócios;
- ações/cotas;
- doações;
- cooperação indireta;
- envolvimento conjunto em múltiplos negócios;
- interesses regionais alinhados;
- defesa pública na Gazeta;
- rivalidade comum contra outro NPC.

---

# Eficiência por personalidade e nível

Cada NPC possui uma personalidade principal que define suas prioridades estratégicas e seus graus de eficiência por área do jogo.

Essa eficiência não representa lucro automático.

Ela altera a qualidade das decisões do NPC:

- escolha de ativos;
- timing de compra;
- agressividade em leilões;
- controle de risco;
- cumprimento de obrigações;
- resposta a eventos;
- capacidade de identificar oportunidades;
- uso de crédito;
- tendência a construir;
- tendência a especular;
- tendência a preservar reputação.

Fonte estruturada:

- [[data/npcs/personality_efficiencies.json|personality_efficiencies.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/personality_efficiencies.json|Godot — personality_efficiencies.json]]

## Áreas avaliadas

| Sigla | Área | Afeta |
|---|---|---|
| IMO | Imóveis / Patrimônio | Compra, venda, aluguel, valorização, terrenos |
| INV | Investimentos | Papéis, ações, dividendos, empresas listadas |
| NEG | Negócios | Comércio, empresas, expansão, operação |
| LEI | Leilões | Lances, disputas privadas, timing de compra |
| GOV | Governança | Impostos, multas, reputação institucional, concessões |
| SOC | Social / Títulos | Filantropia, reputação social, instituições |
| TUR | Turismo / Hotelaria | Hotéis, sazonalidade, regiões turísticas |
| INF | Infraestrutura / Concessões | Água, energia, saneamento, telecom, transporte |

## Graus de eficiência

| Grau | Nome | Efeito prático |
|---|---|---|
| S | Especialista | Decide muito bem naquela área; identifica oportunidades cedo |
| A | Forte | Atua bem e costuma evitar erros importantes |
| B | Competente | Atua normalmente, sem vantagem especial |
| C | Fraco | Age tarde, erra análise ou evita aquele tipo de operação |
| D | Muito fraco | Alta chance de má decisão, negligência ou baixa prioridade |

## Tabela inicial das 12 personalidades

| # | Personalidade | IMO | INV | NEG | LEI | GOV | SOC | TUR | INF |
|---:|---|---|---|---|---|---|---|---|---|
| 1 | Imobiliário / Patrimonialista | S | B | B | A | B | C | C | C |
| 2 | Investidor | B | S | B | C | B | C | C | B |
| 3 | Filantropo | C | B | C | C | A | S | C | C |
| 4 | Empresarial | B | B | S | B | B | C | C | C |
| 5 | Institucional | B | B | B | B | S | A | C | A |
| 6 | Agressivo em Leilões | A | C | B | S | C | D | C | C |
| 7 | Conservador | B | B | B | C | A | B | C | C |
| 8 | Especulador | A | A | C | A | C | D | C | C |
| 9 | Gestor Organizado | B | B | A | B | A | B | B | B |
| 10 | Problemático / Arriscado | B | C | A | A | D | D | C | D |
| 11 | Turístico-Hoteleiro | B | B | A | B | B | C | S | C |
| 12 | Concessionário / Infraestrutura | B | A | B | A | A | C | B | S |

## Evolução por nível

| Nível | Modificador de eficiência | Comportamento |
|---|---|---|
| Aprendiz / Microempresário | -1 grau temporário em áreas secundárias | Ainda erra bastante e tem pouca estrutura |
| Bronze / Pequeno Empresário | Grau normal da personalidade | Atua conforme o perfil base |
| Prata / Empresário Nível 2 | +1 grau em área principal ou secundária forte | Fica mais competitivo |
| Ouro / Gestor Organizado | +1 grau na área principal e +1 em uma secundária | Vira rival avançado e consistente |

Nenhum NPC pode passar de grau S.

Se um bônus elevar uma área acima de S, o excesso vira melhoria de consistência, reduzindo erros, atrasos e decisões ruins naquela área.

Fórmula inicial:

```text
eficiencia_final = grau_base_personalidade
                 + bonus_nivel
                 + bonus_profissionais
                 - penalidade_reputacao
                 - penalidade_caixa/risco
```

---

# Exemplo de implementação

```json
{
  "id": "npc_antonio_valenca",
  "nome": "Antônio Valença",
  "personalidade": "Concessionário / Infraestrutura",
  "nivel": "Prata",
  "eficiencias": {
    "imoveis": "B",
    "investimentos": "A",
    "negocios": "B",
    "leiloes": "A",
    "governanca": "A",
    "social": "C",
    "turismo": "B",
    "infraestrutura": "S"
  },
  "preferencias": {
    "prioriza_concessoes": true,
    "prioriza_reputacao_limpa": true,
    "aceita_divida_alta": true,
    "risco_legal": "baixo"
  }
}
```

---

# Personalidade não trava estratégia

A personalidade define preferência e eficiência, mas não impede o NPC de atuar em outras áreas.

Exemplos:

- um NPC Investidor ainda pode comprar imóveis;
- um NPC Filantropo ainda pode participar de leilões;
- um NPC Empresarial ainda pode investir em papéis;
- um NPC Conservador ainda pode disputar concessões;
- um NPC Turístico ainda pode comprar imóvel fora da área turística;
- um NPC Institucional ainda pode investir em negócios privados.

A diferença é que eles terão prioridades, riscos e qualidade de decisão diferentes.

---

# Rivalidade, parcerias e relações com NPCs

Cada NPC possui uma relação dinâmica com o jogador e com outros NPCs.

Essa relação pode variar entre:

- rivalidade forte;
- rivalidade moderada;
- neutralidade;
- parceria comercial;
- parceria social;
- parceria estratégica.

A rivalidade não deve ser apenas narrativa.

Ela deve afetar decisões práticas dos NPCs, como:

- disputar leilões contra o jogador;
- cobrir propostas em ativos privados;
- comprar papéis de empresas estratégicas;
- tentar bloquear oportunidades;
- fazer provocações públicas;
- reagir a conquistas do jogador;
- evitar ou buscar parcerias;
- apoiar ou não instituições sociais do jogador;
- comentar eventos na Gazeta Patrimonial.

As relações não são fixas.

Um rival pode virar parceiro se houver:

- cooperação comercial;
- participação em negócios em comum;
- doações para instituições sociais;
- respeito indireto;
- interesses alinhados.

Um parceiro pode virar rival se houver:

- disputa direta;
- sabotagem econômica;
- compra agressiva de ativos;
- concorrência em títulos;
- quebra de confiança;
- conflitos em leilões.

Fonte estruturada:

- [[data/npcs/relationship_rules.json|relationship_rules.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/relationship_rules.json|Godot — relationship_rules.json]]

## Escala de relação entre jogador e NPC

| Pontuação | Estado da relação | Comportamento |
|---:|---|---|
| -100 a -70 | Rival declarado | Ataca em leilões, provoca na Gazeta, tenta bloquear oportunidades |
| -69 a -30 | Rival competitivo | Disputa bastante, cobre ofertas, evita parceria |
| -29 a +29 | Neutro | Age por interesse próprio, sem foco especial no jogador |
| +30 a +69 | Parceiro comercial/social | Pode cooperar, investir junto, doar ou evitar ataques diretos |
| +70 a +100 | Aliado estratégico | Pode apoiar projetos, defender publicamente e priorizar cooperação |

## Eventos que aumentam rivalidade

| Evento | Efeito sugerido |
|---|---|
| Jogador vence leilão importante contra NPC | -10 a -25 |
| Jogador cobre proposta privada do NPC | -10 |
| Jogador compra ativo estratégico que o NPC queria | -15 |
| Jogador compra controle de empresa onde NPC tinha interesse | -20 |
| Jogador prejudica dividendos de empresa compartilhada | -20 a -40 |
| Jogador provoca ou ultrapassa NPC em título/reputação | -5 a -15 |
| Jogador domina região principal do perfil do NPC | -10 a -30 |
| Jogador faz oferta agressiva em ativo do NPC | -10 |
| Jogador causa perda indireta ao NPC | -15 a -40 |

## Eventos que reduzem rivalidade e criam parceria

| Evento | Efeito sugerido |
|---|---|
| Jogador e NPC participam do mesmo negócio | +10 |
| Jogador investe em empresa do NPC | +10 a +20 |
| NPC investe em empresa do jogador | +10 a +20 |
| Jogador doa para instituição social do NPC | +10 |
| NPC doa para instituição social do jogador | +10 |
| Ambos compartilham 3 negócios ou mais | +25 |
| Jogador evita disputar ativo estratégico do NPC | +5 |
| Jogador ajuda indiretamente região onde NPC atua | +10 |
| Parceria filantrópica relevante | +15 a +30 |

## Rivalidade por personalidade

| Personalidade | Como rivaliza |
|---|---|
| Imobiliário / Patrimonialista | Disputa terrenos, imóveis premium e regiões de valorização |
| Investidor | Compra papéis estratégicos, disputa controle societário e dividendos |
| Filantropo | Compete por títulos sociais, prestígio e projetos comunitários |
| Empresarial | Abre negócios concorrentes e disputa mercados regionais |
| Institucional | Compete por concessões, reputação limpa e oportunidades do Império |
| Agressivo em Leilões | Rivaliza diretamente, cobre lances e provoca publicamente |
| Conservador | Evita conflito direto, mas pode se afastar se o jogador for arriscado |
| Especulador | Tenta comprar antes, revender caro e capturar ativos em crise |
| Gestor Organizado | Rivaliza por eficiência, estabilidade e reputação empresarial |
| Problemático / Arriscado | Pode criar conflitos, escândalos, provocações e disputas imprevisíveis |
| Turístico-Hoteleiro | Disputa praias, hotéis, restaurantes turísticos e eventos |
| Concessionário / Infraestrutura | Disputa concessões, serviços essenciais e ativos estratégicos raros |

---

# Rivalidade narrativa na Gazeta Patrimonial

A [[docs/modulos/gazeta|Gazeta Patrimonial]] deve transformar rivalidade em narrativa pública.

Situações que podem gerar fala pública:

- NPC vence leilão contra o jogador;
- jogador vence leilão contra NPC;
- NPC conquista título antes do jogador;
- jogador ultrapassa NPC em patrimônio;
- NPC perde empresa ou vai à falência;
- jogador compra ativo desejado por NPC;
- NPC e jogador disputam uma mesma região;
- NPC e jogador viram parceiros comerciais;
- NPC problemático sofre investigação;
- NPC agressivo provoca depois de vitória.

Exemplos de falas:

- "Mais sorte da próxima vez, Janilson."
- "Esse leilão mostrou quem realmente entende de patrimônio."
- "Ele acha que será dono da cidade, mas ainda falta muito chão."
- "Rivalidade faz parte dos negócios. Hoje vencemos uma disputa importante."
- "Apesar das disputas, reconheço que essa parceria pode fortalecer a cidade."

---

# Rivalidade não pode virar trapaça

A rivalidade altera prioridade, agressividade e comportamento do NPC, mas não permite que ele ignore regras do jogo.

Mesmo um rival declarado ainda precisa respeitar:

- caixa disponível;
- limite de leilões;
- limite de papéis;
- reputação;
- exigências de concessão;
- impostos;
- risco de dívida;
- profissionais;
- penalidades;
- possibilidade de falência.

---

# Integração com eficiência

A tabela de eficiência define em que o NPC é bom.

A tabela de rivalidade define contra quem ele usa essa força.

| NPC | Eficiência alta | Rivalidade alta contra jogador gera |
|---|---|---|
| Patrimonialista | Imóveis + leilões | Disputa terrenos e imóveis que o jogador quer |
| Investidor | Papéis | Compra participação em empresas estratégicas |
| Filantropo | Social/títulos | Compete por prestígio e manchetes positivas |
| Agressivo | Leilões | Cobre lances para pressionar |
| Concessionário | Infraestrutura | Disputa concessões raras e caras |
| Turístico | Turismo | Compra terrenos de praia e hotéis antes da alta |

---

# Integrações principais

## Núcleo

NPCs dependem do Núcleo para:

- ciclo mensal;
- avanço de tempo;
- eventos globais;
- save/load;
- autosave;
- processamento periódico.

Relacionado:

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]

## Participantes

NPCs são participantes econômicos.

Relacionado:

- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Leilões

NPCs disputam leilões públicos e futuramente privados.

Relacionado:

- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]

## Bancos e crédito

NPCs podem usar crédito e sofrer cobrança.

Relacionado:

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]

## Gazeta

NPCs aparecem em notícias, falas públicas, rivalidades e eventos narrativos.

Relacionado:

- [[docs/modulos/gazeta|Módulo 20 — Gazeta Patrimonial]]

## Interface

A UI deve futuramente exibir dados dos NPCs em lotes, ativos, rankings, relações e perfis.

Relacionado:

- [[docs/modulos/interface|Módulo 22 — Interface]]

---

# Eventos esperados

Eventos atuais ou esperados relacionados a NPCs:

- `npc_simple_actions_processed`;
- `npc_auction_bids_processed`;
- `auction_bid_placed`;
- `auction_finalized`;
- `lot_purchased`;
- `building_constructed`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_defaulted`;
- `gazeta_news_published`.

Eventos futuros:

- `npc_relationship_updated`;
- `npc_rivalry_started`;
- `npc_partnership_started`;
- `npc_bankrupted`;
- `npc_replaced`;
- `npc_public_statement`;
- `npc_asset_sold`;
- `npc_credit_requested`;
- `npc_forced_auction_started`.

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Balanceamento pendente

Cada personalidade ainda precisa de calibração numérica:

- agressividade em leilão;
- tolerância a dívida;
- preferência por imóveis;
- preferência por papéis;
- preferência por negócios;
- peso de reputação;
- risco jurídico;
- chance de parceria;
- estilo de fala pública;
- tolerância a caixa baixo;
- disposição para financiar;
- chance de vender ativo;
- reação a rivalidade;
- reação a oportunidades;
- prioridade de governança.

---

# Pendências

- Criar IA decisória mais completa.
- Criar rotina de compra e construção mais estratégica.
- Criar uso de crédito por NPCs.
- Criar venda de ativos por NPCs.
- Criar falência.
- Criar substituição de NPC falido.
- Criar parcerias comerciais.
- Criar rivalidade dinâmica funcional.
- Criar falas públicas.
- Criar rankings de NPCs.
- Criar painel de perfil de NPC.
- Criar exibição de relação jogador/NPC.
- Criar comportamento por personalidade em leilões privados.
- Integrar NPCs com investimentos.
- Integrar NPCs com filantropia.
- Integrar NPCs com concessões.
- Integrar NPCs com penalidades.
- Integrar NPCs com Gazeta de forma mais profunda.
- Criar testes específicos para comportamento de NPC.
- Criar testes de ciclo longo com NPCs ativos.

---

# Critério de conclusão

O Módulo 14 será considerado completo quando:

- NPCs tiverem personalidade aplicada em decisões reais;
- NPCs comprarem, venderem, construírem e disputarem leilões estrategicamente;
- NPCs usarem crédito quando fizer sentido;
- NPCs pagarem ou atrasarem obrigações;
- NPCs puderem quebrar financeiramente;
- NPCs puderem ser substituídos;
- rivalidade afetar decisões reais;
- parcerias afetarem decisões reais;
- Gazeta publicar eventos relevantes de NPCs;
- UI exibir perfil, relação e reputação de NPCs;
- NPCs seguirem as mesmas regras-base do jogador;
- testes cobrirem ciclos longos com comportamento NPC.

---

# Status geral

| Área | Status |
|---|---|
| Estrutura de NPCs | Parcial funcional |
| Criação de 12 NPCs iniciais por catálogo de dados | Implementado |
| `personality_id` | Implementado |
| Antônio Valença como NPC de ciclo MVP | Implementado |
| `Participant.create_npc()` | Implementado |
| Estado econômico base de NPC | Parcial funcional |
| Ações simples de NPC | Parcial funcional |
| Escolha de lote público | Parcial funcional |
| Abertura de leilão público imperial | Parcial funcional |
| Lances de NPC | Parcial funcional |
| Construção em lote vazio | Parcial funcional |
| Pontuação por classe/demanda/vocação | Parcial funcional |
| Personalidades documentadas | Parcial funcional |
| Eficiência por perfil | Parcial funcional |
| Rivalidade | Parcial funcional |
| Parcerias | Parcial funcional |
| Falas públicas | Pendente/parcial |
| Uso estratégico de crédito | Pendente/parcial |
| Falência | Pendente |
| Substituição | Pendente |
| Venda de ativos | Pendente |
| Leilões privados | Pendente |
| Concessões | Pendente |
| Reputação dinâmica | Pendente/parcial |
| UI de perfil de NPC | Pendente |
| Gazeta profunda para NPCs | Pendente/parcial |

# Status dos Módulos — Implementação Atual

Data: 2026-06-05

Este documento compara os módulos definidos na documentação com o que já existe no projeto Godot/dados/testes.

## Contagem após organização

| Fonte | Quantidade | Observação |
|---|---:|---|
| `11_modulos/MODULOS_OFICIAIS_IP.md` | 24 módulos | Referência canônica vigente. |
| `11_modulos/ARVORE_DE_MODULOS.md` | 24 módulos | Reorganizada para seguir a taxonomia oficial. |
| `docs/modulos/` | 24 arquivos de módulo | Um arquivo individual por módulo oficial. |
| `docs/submodulos/` | 24 índices de módulo | Núcleo, Participantes, Mapa e NPCs têm detalhamento avançado; módulos 4-13 e 15-24 têm base documental inicial. |
| `docs/regras/` | 12 arquivos temáticos + índice | Regras transversais derivadas de `01_documentacao/REGRAS_GERAIS_IP.md`. |
| `02_godot_project/ip---imperio-patrimonial/addons/gut/` | 1 addon | GUT v9.6.0 instalado e habilitado no projeto Godot. |
| `01_documentacao/DOCUMENTACAO_MESTRE_IP.md` | 23 módulos numerados | Documento histórico maior; deve ser lido junto da taxonomia oficial. |

Referência de prioridade atual: `11_modulos/MODULOS_OFICIAIS_IP.md` com 24 módulos.

Consolidação aplicada:

- `Precificação, Avaliação e Negociação` foi preservado dentro de `Terrenos, Imóveis e Construções` e `Leilões Públicos, Privados e Mercado Secundário`.
- `Transportes e Logística` foi preservado dentro de `Mapa, Regiões e UPT`, `Turismo e Hotelaria` e `Utilidades e Serviços Essenciais`.
- `Áudio e Ambientação` foi preservado dentro de `Interface, Gráficos e Manual do Jogador`.
- `Multiplayer Futuro` permanece como módulo 24 e fora do MVP.
- `01_documentacao/REGRAS_GERAIS_IP.md` consolida regras operacionais sem criar novos módulos oficiais.

## Submódulos e itens internos

No Documento Mestre, apenas alguns módulos têm seção explícita chamada `Submódulos`:

| Módulo | Submódulos explícitos |
|---|---:|
| Núcleo do Jogo | 7 |
| Participantes, Jogador e Progressão | 8 |
| Mapa, Regiões e UPT | 10 |
| Gazeta Patrimonial | Módulo oficial 20. No Documento Mestre, a seção interna 23 concentra Notícias, Reportagens e Entrevistas; a referência antiga a módulo 19 foi corrigida como erro de numeração. |

Na `ARVORE_DE_MODULOS.md`, os itens internos foram reorganizados sob os 24 módulos oficiais. A pasta `docs/submodulos/` agora possui índice para todos os 24 módulos oficiais.

### Módulo 1 — Núcleo do Jogo

Submódulos oficiais do Núcleo:

| # | Submódulo | Status |
|---:|---|---|
| 1 | Calendário e tempo do jogo | Parcial |
| 2 | Ciclos mensais | Parcial |
| 3 | Ciclos anuais | Parcial |
| 4 | Eventos globais | Parcial |
| 5 | Processador de renda, custos, impostos e obrigações | Parcial |
| 6 | Barramento de eventos entre módulos | Parcial |
| 7 | Sistema de salvamento/carregamento | Parcial |

Documentação individual dos submódulos do Núcleo:

- `docs/submodulos/nucleo/01_calendario_tempo.md`
- `docs/submodulos/nucleo/02_ciclos_mensais.md`
- `docs/submodulos/nucleo/03_ciclos_anuais.md`
- `docs/submodulos/nucleo/04_eventos_globais.md`
- `docs/submodulos/nucleo/05_processador_economico.md`
- `docs/submodulos/nucleo/06_barramento_eventos.md`
- `docs/submodulos/nucleo/07_salvamento_carregamento.md`
- `docs/submodulos/nucleo/_index.md`
- `docs/regras/regras_nucleo.md`

Nenhum submódulo do Núcleo está completo ainda. O núcleo já sustenta o MVP, mas ainda precisa processar obrigações completas, ciclo diário de obras/leilões/vencimentos, ciclo anual/sazonal e lista final de eventos oficiais.

### Módulo 2 — Participantes, Jogador e Progressão

Documentação individual criada em `docs/submodulos/participantes/`:

- `01_perfil_jogador.md`
- `02_perfil_npcs.md`
- `03_caixa_fluxo_financeiro.md`
- `04_patrimonio_liquido.md`
- `05_renda_liquida_mensal.md`
- `06_niveis_progressao.md`
- `07_limites_operacionais.md`
- `08_estado_legal_reputacional.md`

Correção aplicada: o arquivo `docs/modulos/participantes.md` usa agora o nome oficial `Participantes, Jogador e Progressão`.

Implementação consolidada nesta rodada:

- `GameState.player` é a fonte real do jogador.
- `GameState.npcs` possui 12 NPCs iniciais com personalidades únicas e alinhadas ao Módulo 14.
- Participantes possuem caixa, renda, patrimônio, ativos, dívidas, profissionais, reputação, estado legal, restrições e extrato.
- Save/load persiste jogador e NPCs.
- Compra de terreno e construção registram ativos e transações.
- Renda mensal e patrimônio líquido podem ser derivados do portfólio do participante.
- Fechamento mensal processa jogador e NPCs.
- Limites operacionais de leilão comum consideram nível, profissionais e estado legal.
- Reputação institucional bloqueia concessões e leilões institucionais, mas não leilão comum por si só.
- Bloqueios iniciais retornam motivo para leilões, papéis, crédito e concessões.
- Primeiro ciclo econômico de NPC implementado: Antônio Valença (`npc_001`, imobiliário/patrimonialista) pode escolher lote público, abrir leilão, dar lance e iniciar construção em lote privado vazio após vencer.
- Teste GUT de 6 meses valida o ciclo do NPC: leilão, vitória, construção, conclusão de obra, renda mensal e aumento de patrimônio.
- `data/participants/progression_rules.json` registra a tabela estruturada inicial de níveis, limites, reputação e estados legais.

Ainda falta no Módulo 2:

- expandir ações econômicas reais dos NPCs além do ciclo inicial de lote, leilão e construção;
- UI/catálogo de profissionais;
- integração dos bloqueios com leilões, investimentos, crédito e concessões reais;
- transições automáticas de estado legal;
- extrato financeiro com tela, filtros e relatórios por período;
- remoção dos ajustes manuais quando ativos, dívidas e investimentos estiverem todos persistidos;
- persistência completa do portfólio jogável junto do mapa.

### Módulo 3 — Mapa, Regiões e UPT

Documentação individual criada em `docs/submodulos/mapa/`:

- `_index.md`
- `01_regioes_bairros.md`
- `02_terrenos_lotes.md`
- `03_upt_total_ocupada.md`
- `04_vocacao_regional.md`
- `05_classe_localizacao.md`
- `06_areas_bloqueadas.md`
- `07_infraestrutura_regional.md`
- `08_capacidade_residencial.md`
- `09_capacidade_turistica.md`
- `10_mapa_visual.md`
- `11_desbloqueio_bairros_projetos.md`
- `12_sistema_navegacao_mapa.md`
- `13_organizacao_bairros_quadras.md`
- `apoio_transportes_logistica.md`

Documentação ampliada nesta rodada com base na seção 7 do Documento Mestre:

- UPT como métrica abstrata de ocupação territorial.
- UPT v0.3 com referência de 11.000 UPT totais, 1.900 a 2.000 lotes jogáveis e 1.250 a 1.590 construções econômicas ativas no late game.
- `region_upt_distribution.csv` registra a distribuição assimétrica dos 22 bairros por vocação, UPT total, lotes jogáveis e faixa de construções finais esperadas.
- Mapa inspirado em Natal/RN com nomes fictícios e identidade própria.
- Regras de áreas desbloqueáveis: poucos terrenos liberados por vez, idealmente 3, começando pelos menos estratégicos.
- Campos planejados para `Region` e `LandPlot`.
- Separação entre estrutura territorial do Módulo 3 e aquisição/construção do Módulo 4.
- Implementação inicial em código: lotes recebem bairro, classe, vocação, zona, tipo de lote, preço calculado e status bloqueado/disponível.
- Agregação inicial de UPT por mapa/região e desbloqueio gradual por região/interesse.
- Regra de expansão territorial consolidada: desbloqueio deve ser bairro por bairro, com cerca de 25% da área/UPT do bairro liberada por vez, começando pelos lotes piores e mais baratos, sem abertura em massa de macroparte do mapa.
- Refatoração do Módulo 3: `scripts/map/map_state.gd` concentra criação/consulta de lotes, preço territorial, UPT, desbloqueio e manifestação de interesse; `GameState` permanece como orquestrador fino/fachada pública.
- `neighborhoods.csv` alinhado à imagem de referência do mapa base, com 22 bairros fictícios: Porto Azul, Nova Redinha, Dunas do Sol, Jardim Potengi, Mar Serena, Mirante Azul, Vale Verde, Rio Claro, Lagoa Clara, Alto do Farol, Centro Imperial, Jardim das Palmeiras, Bela Enseada, Costa Clara, Praia Bela, Vila Atlântica, Morada do Vento, Parque dos Coqueiros, Ponta Dourada, Nova Esperança, Recanto das Pontes e Distrito das Dunas.
- Submódulos alinhados à lista 7.6 do Documento Mestre: Capacidade residencial e Capacidade turística agora são documentos separados; Transportes/Logística ficou como documento de apoio.
- Regras de expansão urbana adaptadas: além da fatia de 25% por bairro, foram definidos dados iniciais de adjacência e projetos de desbloqueio por maturidade, infraestrutura verde, ponte, transporte, saneamento, logística, turismo e reputação institucional. `RegionUnlockProcessor` avalia projetos disponíveis, andamento e conclusão; `GameState` mantém o papel de orquestrador fino.
- Malha viária inicial implementada como infraestrutura funcional: `road_infrastructure.csv` define acesso viário, qualidade da rua, acesso principal, tipo de via e fator logístico por bairro; `MapState` propaga esses campos para lotes e calcula fatores derivados; `MapGenerator` desenha `RoadLayer` com ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária.
- Guia ativo do bairro inicial: `docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial.md`, focado em ruas/calçadas, miolos de quadra, marcos integrados, construções por porte, rótulos discretos, bloqueados/próxima abertura e validação visual.

## Status por módulo oficial

| # | Módulo oficial | Status | O que já existe |
|---:|---|---|---|
| 1 | Núcleo do Jogo | Parcial funcional | `GameState` como orquestrador, `Calendar` (RefCounted estático), `BalanceCatalogLoader` para carga centralizada de CSVs de balanceamento, `DataTableLoader` para leitura tipada de CSVs, `GameStateSnapshotProcessor` para montagem/hidratação de snapshot save/load, `MonthlyCycleProcessor` para fechamento mensal financeiro do jogador/NPCs, `AnnualCycleProcessor` para resumo anual estrutural, ranking básico de NPCs, auditoria anual e sazonalidade turística anual, `EconomyProcessor` com `process_monthly_cycle()`, `calculate_living_cost()` e `generate_monthly_bills()` (gera pending_bills de custo de vida, utilidades, IPTU e IR), IPTU apenas sobre ativos imobiliários tributáveis via `Participant.calculate_taxable_property_value()`, eventos `day_started`/`day_ended`/`month_processed`/`year_started`/`bills_paid`, autosave configurável na virada de mês, `EventBus` com histórico, `Persistence` com save/load de participantes/mapa/leilões/Gazeta. `Participant` expandido com `add_pending_bill()`, `pay_pending_bills()`, `pay_pending_bill()`, `get_pending_bills_total()`. `GameState` expõe `get_player_pending_bills()`, `pay_player_pending_bills()`, `pay_player_pending_bill()`, `get_player_pending_bills_total()`. GUT valida ciclos, pending_bills, economia, eventos, processador mensal direto, processador anual direto e ciclo anual de 365 dias. GovernanceProcessor lança multas como pending_bills, sem desconto automático de caixa, `_check_late_bills()` respeita carência antes de multar contas antigas e a suíte cobre NPCs bloqueados/falidos e escalada legal mensal de NPC por conta atrasada. Contrato de dados formalizado: `data/balance/*.csv` é fonte canônica, `data/balance/json/*.json` é gerado por `csv2json.py`, e pytest valida schemas, espelho Godot e JSONs atualizados. CI em `.github/workflows/ci.yml` roda contratos de dados, Pytest e GUT em push/PR. Extension points documentados para futuros módulos (dívidas, multas, profissionais). Ainda sem obrigações anuais completas, concessões anuais, auditoria com processo/defesa/multa real e UI dedicada de fechamento anual. |
| 2 | Participantes, Jogador e Progressão | Parcial | `scripts/participants/participant.gd`, `GameState.player`, `GameState.npcs` com NPCs ativos em runtime, catálogo de 12 NPCs em `data/npcs/initial_npcs.json`, ativação progressiva por nível do jogador (3 Aprendiz, 6 Bronze, 9 Prata, 12 Ouro), save/load de participantes, caixa, patrimônio/renda derivados, extrato financeiro básico com origem/ativo, processamento mensal de NPCs, tabela `data/participants/progression_rules.json`, níveis, limites, profissionais como bônus, reputação/estado legal e bloqueios iniciais. A progressão numérica fica em Aprendiz 1, Bronze 2, Prata 3 e Ouro 5, preservando espaço para nível intermediário/futuro sem liberar profissionais avançados antes da hora. O primeiro ciclo de NPC já abre leilão de lote, dá lance, vence, constrói, conclui obra e recebe renda em teste de 6 meses. Ainda sem UI de profissionais e integração final com investimentos/crédito/concessões. |
| 3 | Mapa, Regiões e UPT | Parcial | `MapState` extraído como domínio territorial do Módulo 3; `RegionUnlockProcessor` extraído como domínio de projetos de desbloqueio; `RegionUnlockFlowProcessor` aplica custo, transação e conclusão de projetos territoriais; `GameState` atua como orquestrador/fachada. Mapa visual 50x40, lotes clicáveis, `neighborhoods.csv`, `upt.csv`, `region_upt_distribution.csv`, `region_adjacency.csv`, `region_unlock_rules.csv`, `road_infrastructure.csv`, lote ligado a bairro/classe/vocação/zona/tipo/infraestrutura viária, preço calculado por bairro/classe/UPT/demanda, UPT por lote, resumo UPT por mapa/região, bloqueio por capacidade, desbloqueio gradual por bairro/região, interesse e projeto urbano, sem liberação em massa de macroparte do mapa. A abertura inicial começa pelo bairro mais barato (`Nova Esperança`) e usa um mínimo jogável de 3 lotes; a grade 50x40 distribui bairros em blocos contíguos ponderados por `playable_lots` da UPT v0.3, aproximando 2.000 células visuais dos 1.990 lotes jogáveis planejados; bairros comuns ficam em torno de 70 a 100 lotes e bairros estratégicos progridem acima disso. As próximas liberações seguem cerca de 25% da UPT do bairro, começando pelos lotes piores e mais baratos; a regra antiga de 50% para primeira expansão foi removida. O estado básico salva em `map.lots`; projetos em andamento salvam em `map.region_unlock_projects`. O visual padrão do mapa usa modo `ownership`: preenchimento por propriedade/status, com azul para jogador, cor do NPC para concorrentes, cinza para disponível, escuro para bloqueado, laranja para leilão e amarelo para obra. A API de modos visuais (`ownership`, `region`, `vocation`, `class`, `upt`, `activity`, `expansion`) existe em `map_generator.gd`/`lot.gd`, mas o HUD principal expõe apenas Propriedade, Bairro, Obras e Gestão para reduzir ruído e evitar filtros técnicos pesados no fluxo comum. O modo `region` pinta cada bairro com cor própria, mantém faixa de classe/status e exibe `RegionOverlays` com moldura/rótulo 3D por bairro; rótulos somem no zoom próximo para não cobrir lotes. O modo `expansion` segue disponível como leitura técnica interna, pintando origem, próximo bairro disponível, projeto ativo e bairro desbloqueado a partir de `GameState.get_region_expansion_visual_state()`. `RoadLayer` desenha ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária como infraestrutura não clicável. `NeighborhoodSectorLayer` divide o bairro atual/focado em setores visuais de liberado, próxima abertura e bloqueado; `NeighborhoodContextLayer` exibe rótulo discreto do bairro atual/focado e percentual liberado. `QuadraLayer` usa material por vocação/uso dominante para diferenciar quadras residenciais, comerciais, turísticas, institucionais, verdes e mistas. `StrategicLandmarks` desenha marcos de porto, centro urbano, lagoa, instituição/farol, parque, dunas/turismo, ponte/transporte, órgãos do Governo Imperial e marcos locais do bairro inicial; marcos não governamentais agora são clicáveis e abrem `StrategicLandmarkDetailDialog` com leitura territorial do que o bloco representa. `Nova Esperança` possui Praça e Ponto de Serviços como marcos não econômicos. A UI de região já mostra projetos e botão de início. Ainda sem bairros desenhados como áreas orgânicas avançadas, sem UI dedicada de interesse territorial, sem tela de histórico de desbloqueios e sem estética final de ruas. |
| 4 | Terrenos, Imóveis e Construções | Parcial | `scripts/core/terrain_processor.gd` concentra compra de lote, criação de ativo de terreno, construção instantânea de compatibilidade e início de obra em andamento, com desconto de caixa, propriedade, ativos físicos em `Participant.assets`, extrato, UPT e estado do lote. `GameState.purchase_lot()`, `construct_on_lot()` e `start_construction_on_lot()` permanecem como fachada pública para UI/testes, aplicando mapa/participante, eventos e recálculos. `ConstructionProcessor` processa progresso diário, finalização de obras, dias de construção e criação pública de `BuildingAsset`. `RealEstateValuationProcessor` recalcula `market_value` de terrenos e construções por retrato local de população, ocupação, demanda, crescimento, empregos, degradação e classe do bairro; o aluguel-base dos imóveis acompanha essa valorização preservando a regra de aluguel vigente. Regras consolidadas em `docs/regras/regras_terrenos.md`. Ainda sem venda, reforma, expansão, manutenção, abandono, interdição ou disputa privada. |
| 5 | Estados Visuais dos Ativos | Parcial | `visual_state` persistido em `GameState.map_lots`, `GameState.set_lot_visual_state()` com validação e evento `lot_visual_state_changed`, convenção visual procedural por cor no `Lot.gd`, obra em andamento com altura proporcional ao progresso, painel exibindo estado visual, dias e percentual da obra, estados ativos `terreno_vazio`, `obra_em_andamento`, `ativo_concluido`, `em_leilao_publico` e `bloqueado`, além de estados reservados para premium, degradação, leilões privados/forçados/concessão, interdição e recuperação. Ainda sem regras econômicas completas de manutenção, degradação, interdição e recuperação. |
| 6 | População, Demanda e Crescimento Urbano | Parcial | `GameState.regional_population` calcula resumo por bairro com população, capacidade residencial, ocupação, demanda comercial, demanda de serviços, score de crescimento urbano, empregos (Step D) e degradação regional (Step E). Módulos estáticos: `PopulationSystem`, `RegionalJobs`, `RegionalDecay`. Regras em `population_rules.csv`, `demand_rules.csv`, `urban_growth_rules.csv`, `occupancy_rules.csv`, `jobs_rules.csv`, `decay_rules.csv`. `GameState.recalculate_asset_revenues_from_regional_demand()` orquestra a atualização econômica derivada do retrato regional: receita comercial, valor de terrenos, valor de prédios e aluguel-base. `RegionalInfoPanel` com colunas de população, ocupação, empregos, demanda e crescimento; o botão `Ver` abre `RegionDetailDialog` com população, capacidade, ocupação, média salarial estimada por salário mínimo base de R$ 1.621,00, reajuste anual de 8% para renda mínima e 4% para rendas maiores, empregos, demanda, UPT, lotes, crescimento, degradação e acesso viário. `PopulationNewsConnector` publica notícias de ocupação, população, crescimento, empregos e degradação. `RegionalDecay.calculate_decay()` aplica degradação por imóveis abandonados e baixa ocupação, com recuperação. Ainda sem serviços/turismo/logística variáveis (Step F) e vocação dinâmica (Step G). |
| 7 | Vocação Regional e Localização | Parcial | `neighborhoods.csv` tem classe, vocação, demanda e fator turístico. Lotes já herdam bairro, classe, vocação e zona; classe/demanda/UPT já afetam preço do terreno. Ainda falta afetar renda, ocupação e recomendações por tipo de empreendimento. |
| 8 | Negócios e Catálogo de Ativos | Parcial | Catálogo inicial de imóveis/negócios em `property_types.csv` com porte, nível, exigência de contador, maturidade inicial, prazo de maturação, risco base e `operation_regime`. Negócios comerciais comuns já têm receita ajustada pela demanda regional e maturidade mensal. Comércio de venda diária (`day_business` e `essential_business`) recebe caixa diariamente via `AssetRevenueProcessor`, enquanto o fechamento mensal exclui essa parcela do pagamento em caixa para evitar duplicidade e mantém a competência para impostos, custos e relatórios. Imóveis e negócios construídos preservam `base_market_value` e passam a ter `market_value` valorizado pelo contexto urbano via `RealEstateValuationProcessor`; custos, IPTU e aluguel-base são recalculados a partir dessa valorização sem substituir a regra original de aluguel. Ainda sem exigência ativa de profissionais, serviços/turismo/logística variáveis ou falência. |
| 9 | Turismo e Hotelaria | Parcial | Hotel/pousada em dados, fórmula básica e ocupação média simplificada. `TourismSeasonProcessor` define a curva anual inicial de sazonalidade por mês e entrega resumo anual ao payload `year_started`. Ainda sem impacto mensal real da sazonalidade na receita, eventos turísticos ou demanda reprimida. |
| 10 | Utilidades e Serviços Essenciais | Parcial | Utilidades ainda são agregadas financeiramente nos ativos, mas já alimentam o mercado de infraestrutura com carga separada por serviço. `InvestmentProcessor` calcula demanda de energia, água, saneamento, telecom, gás e coleta a partir de prédios ativos, população, demanda comercial, empregos, renda dos ativos e perfil de uso por tipo de construção. Papéis e concessões usam esse retrato para valor, lance mínimo, receita, custo, lucro mensal, estimativa tarifária, margem, risco de falha e pressão de fiscalização. Ainda sem rede territorial real por concessionária, aplicação das tarifas separadas no boleto de cada ativo, eventos de falha, multa, renovação e cassação. |
| 11 | Bancos, Crédito e Financiamentos | ✅ Implementado | `BankProcessor` (RefCounted estático): análise de crédito com score (0-100), empréstimos (SAC, até 36 meses, juros por faixa de risco), financiamento imobiliário (até 120 meses, entrada 20%, taxa anual), garantias (60% ativos empréstimo, 80% financiamento), cobrança mensal com multas, inadimplência com escalada legal, integração com `GameState.advance_day()`, payloads de eventos de cobrança via `build_collection_events()`, `EventBus` emitido pelo `GameState`, `NotificationManager`, API pública (`request_loan`, `request_financing`, `analyze_credit`, `get_player_active_loans`, `get_player_total_debt`). `BankPanel.tscn` usa `BackendModulePanel` para exibir score, risco, dívida total e contratos ativos; UI bancária dedicada ainda é futura. 23 testes GUT focados. |
| 12 | Investimentos, Papéis e Dividendos | Parcial funcional | `stocks.csv`, carregamento de 12 ações iniciais no `GameState` e `InvestmentProcessor` para compra, venda, consolidação de posição, valor de mercado, dividendo mensal médio e mercado dinâmico. `GameState` atua como fachada fina em `get_player_stock_market_summary()`, `buy_player_stock()` e `sell_player_stock()`, delegando o cálculo de preço/yield ao `InvestmentProcessor`. Os preços e yields iniciais foram recalibrados por referência setorial brasileira, antes dos multiplicadores urbanos. Papéis de energia, água/saneamento, telecom, gás, coleta, shoppings/consumo, turismo, logística, bancos e seguros respondem a prédios ativos, população, demanda comercial, empregos, renda dos ativos e carga separada de energia, água, saneamento, telecom, gás e coleta; a valorização continua progressiva, mas o multiplicador de dividendos foi suavizado para não gerar yields irreais no início/meio do jogo. Papéis de infraestrutura carregam serviço condutor, carga e estimativa financeira do serviço. Ativos de concessão também são atualizados pelo mesmo retrato urbano por serviço. A UI 22A possui aba `Carteira` para papéis/ações possuídos, dividendos mensais e catálogo disponível, com botão **Bolsa Imperial** que abre popup central com resumo superior em tabela rolável de todos os papéis possuídos, valor e dividendo mensal individual, somas da carteira, análise, preço médio comprado quando há posição, simulação de ordem, compra e venda. A compra/venda do jogador debita/credita caixa, atualiza ativos `stock`, registra transação e emite `stock_purchased`/`stock_sold`. Ordens aceitam 0 a 1000 papéis por empresa/ticker; 0 é neutro na UI e a execução real começa em 1 papel, limitada por caixa, posição, estado legal e teto de 1000 por empresa. Ainda sem NPCs operando ações, livro de ofertas, calendário real de proventos, gráficos, histórico de preço, volatilidade aplicada e controle societário. |
| 13 | Leilões Públicos, Privados e Mercado Secundário | Parcial | `GameState.auctions` persiste leilões, mas a regra de domínio do leilão público imperial foi extraída para `scripts/core/auction_processor.gd`: snapshots, consulta de leilão ativo por lote, contagem de leilões liderados, criação, lance mínimo de 70% do valor avaliado no protótipo, aplicação de lance, prazo por classe, extensão simples no fim do prazo e fechamento com/sem vencedor apenas após o prazo. `GameState` permanece fachada para validar participante, caixa, limite operacional, liquidação financeira, eventos, mapa, NPCs e UI. O fluxo já cobre criação de leilão público de terreno, lances com incremento mínimo, encerramento automático diário, cobertura simples por NPCs conforme caixa/limite/personalidade/localização sem reação automática do painel de lote, transferência de terreno e controles básicos no painel do lote. Concessões MVP usam catálogo dinâmico no momento do leilão: energia, água/saneamento, telecom, gás e coleta recebem valor de mercado, lance mínimo, receita, custo, lucro mensal, carga, estimativa tarifária, risco de falha e pressão de fiscalização conforme a cidade real, e o ativo institucional vencedor preserva esses dados. NPCs simples já conseguem iniciar leilão público de lote, dar lance mínimo e arrematar no ciclo. Regra de leilão privado documentada e implementada no fluxo: ao fim do prazo, melhor oferta aguarda decisão do vendedor; `AuctionDetailDialog` exibe contador regressivo, `Aceitar lance` e `Recusar venda` para o vendedor jogador, mantendo os botões desabilitados até `awaiting_seller_decision`. Ainda sem rivalidade/parceria avançada, leilão forçado e renovação/cassação de concessões. |
| 14 | NPCs, Personalidades e Estratégias | Parcial | Documentação de separação entre participante e comportamento de NPC, 12 personalidades, tabela S/A/B/C/D, JSON de eficiência e regras de rivalidade/parceria. `GameState.npcs` mantém NPCs ativos por progressão do jogador, começando com 3 e liberando 6/9/12 conforme nível; `NpcDecisionProcessor.plan_simple_monthly_actions()` planeja contratação, construção em lote próprio e entrada em leilão sem alterar estado; `NpcActionExecutor.execute_simple_monthly_action_plans()` executa os planos via fachada pública do `GameState`; `GameState.process_npc_simple_actions()` coordena plano, execução e evento. O `npc_001` Antônio Valença roda um ciclo MVP patrimonialista: escolhe lote por score, abre leilão público, dá lance dentro do teto, arremata, inicia construção, conclui obra e recebe renda. O ciclo semestral está coberto por GUT. Ainda sem IA avançada, rivalidade/parceria operacional, Gazeta narrativa por fala pública, crédito, falência e estratégias completas por todas as personalidades. |
| 15 | Sistema de Governança Patrimonial | Parcial | `scripts/core/governance_processor.gd` como RefCounted estático. Integrado ao `GameState.advance_day()` no ciclo mensal. Processa: multas por contas em atraso (teto de 2% do valor), respeitando `late_bill_days_grace` e evitando multa repetida na mesma conta de origem; penalidades de reputação institucional; escalada de estado legal (regular → notificado → restrito → bloqueado); multas por falta de profissionais obrigatórios declarados pelo ativo construído (`requires_accountant`/`requires_manager`), com teto de 10% do valor do imóvel afetado; bônus de reputação por mês limpo. Multas de governança são lançadas como `pending_bills` de tipo `governance_fine`, sem desconto automático direto do caixa. `AnnualAuditProcessor` gera auditoria anual estrutural sem mutar estado, consolidando risco, pendências, estado legal, reputação institucional, restrições e achados por participante no payload `year_started`. Eventos emitidos: `governance_fine_applied`, `governance_legal_state_changed`. Regras em `governance_rules.csv`. Painel genérico de Governança disponível no `RightDock` via `BackendModulePanel`, com estado legal, restrições, reputação, contas pendentes e atalho `Detalhes do Império`. Mapa visual já possui malha institucional do Governo Imperial em `StrategicLandmarks`: posto local no bairro inicial, órgãos principais em bairros estratégicos e unidades distritais nos demais. Órgãos `governance_*` são clicáveis e abrem `GovernanceDetailDialog`, popup institucional com dados do órgão, bairro, estado legal, reputação, contas pendentes e funções do Império. Ainda sem processos/acordos completos, histórico institucional e UI dedicada avançada. |
| 16 | Penalidades, Prisão e Gestão Assistida | Parcial | Estado legal e restrições operacionais já são funcionais em `Participant`: `regular`, `notificado`, `restrito`, `bloqueado` e `falido` aplicam bloqueios de concessões, crédito, leilões e investimentos conforme o caso. `Participant.can_start_operation()` valida operações bloqueadas; `GovernanceProcessor` escala estado legal por reincidência e `BankProcessor` pode aplicar restrição de crédito por inadimplência. Dashboard, barra inferior, painel de NPCs e Governança expõem parte desses efeitos. Ainda sem prisão, gestão assistida, processo judicial, execução/leilão forçado e UI dedicada de penalidades. |
| 17 | Profissionais, Habilidades e Educação | Parcial funcional | `ProfessionalProcessor` (RefCounted estático), `ProfessionalFlowProcessor` para fluxo de contratação/demissão e payloads de evento, `professional_types.csv` com 16 profissionais, contratação/demissão via `GameState`, eventos `PROFESSIONAL_HIRED`/`PROFESSIONAL_FIRED`, 4 profissionais MVP (contador N1, gerente N1, consultor leilões, gestor patrimonial), bônus operacional e de investimento integrados aos limites, governança multa ausência de profissional obrigatório apenas quando um ativo construído exige esse profissional, NPCs contratam automaticamente (contador nível Bronze, gerente nível Prata, consultor por personalidade, gestor patrimonial por ativos), `ProfessionalProcessor.has_accountant()`, `has_manager()`, `get_hired_categories()`. A escada de contadores está alinhada ao documento: N1 nível 1, N2 nível 3, N3 nível 5 e Escritório de Contabilidade nível 5. A página **Equipe** da Central de Gestão lista contratados/disponíveis com nome civil, custo mensal, bônus, requisitos operacionais e executa detalhes/contratar/demitir pelas fachadas do `GameState`; `ProfessionalDetailDialog` mostra retrato, nome civil, função, capacidade, cobertura operacional e o que o profissional pode fazer; o fechamento mensal recalcula custos antes de gerar contas para incluir equipe no boleto operacional; `ConstructionProcessor` persiste `required_professional`/`requires_manager` no ativo construído. 28 testes GUT de profissionais + cobertura de UI da Central, incluindo escada de custos por mercado e escada de liberação dos contadores. Pendente: cursos/habilidades, dicas/oportunidades e telas profundas para advogados, auditores e diretoria. |
| 18 | Filantropia, Instituições Sociais e Títulos | Não implementado | Apenas documentação. |
| 19 | Reputação e Relacionamentos Institucionais | Parcial | `Participant.adjust_reputation()` opera reputações `institutional`, `social` e `business` em faixa -100..100. Reputação institucional baixa bloqueia concessões e participa de requisitos territoriais/concessões; reputação empresarial baixa bloqueia crédito e compõe o score bancário. Governança reduz reputação institucional por atraso e concede bônus por mês limpo. Dashboard, NPCs e painel de Governança exibem reputação. Ainda sem reputação regional ativa, histórico de variação, relação reputacional profunda com NPCs/Império, títulos/filantropia e UI dedicada. |
| 20 | Jornal / Gazeta Patrimonial | Parcial | `Gazeta` autoload criado com fila `news_items`, entidade `NewsItem` básica, snapshot/save-load e gatilhos automáticos para leilão aberto/finalizado, compra direta e construção. Notícias podem marcar `toast_visible=false` quando devem ficar apenas no jornal; construção concluída permanece registrada na Gazeta, mas não duplica o toast específico de participante/lote. Ainda sem UI, templates avançados, filtro de repetição e gatilhos de título, multa, falência, parceria, turismo, concessão e escândalo. |
| 21 | Notificações, Eventos e Alertas | Parcial | `NotificationManager` como autoload (`scripts/ui/notification_manager.gd`), conectado aos eventos relevantes do `EventBus` para Gazeta, compra de lote, construção, leilões, contas, fechamento mensal e crédito. `day_started` não gera mais toast de "Novo dia", para não poluir a aceleração diária. Notícias da Gazeta com `toast_visible=false` são ignoradas como toast, evitando duplicidade quando há um evento direto mais específico, como construção com participante e lote. Toast notifications com animação slide-in/slide-out, 4 tipos (info/success/warning/alert), MAX_VISIBLE=5 e quebra de linha para mensagens longas. Testes GUT em `test_ui_panels.gd`. Pendente: timer customizado por duração e preferências de ruído por tipo. |
| 22 | Interface, Gráficos e Manual do Jogador | Parcial | UI nova 22A com `UIManager` autoload, `PanelRegistry`, `TopBar`, `LeftDock`, `RightDock`, `BottomStatusBar`, `ToastLayer`, `ModalLayer` e `MapModeSelector`. `UIStyle` limita fontes estilizadas a 11-14 e os overrides diretos da UI foram ajustados para respeitar essa escala. `Main` exibe `StartupLoadingLayer` com a referência visual `startup_city_333.png` antes de montar UI/mapa e remove o overlay quando o bootstrap visual do `MapGenerator` conclui; `startup_city_111.png` fica como fallback de macrovisão. `DashboardPanel` abre como primeira tela no `LeftDock`, mostra o Resumo inicial e consolida caixa, patrimônio, receita, custos, dívida, score de crédito, contas, ativos, profissionais, governança, leilões, UPT, regiões, NPCs, Gazeta e eventos, sem duplicar links de navegação; no bloco de cidade, bairros aparecem como progresso liberado/total (`01/22`, `02/22`...), não como catálogo carregado bruto. `RightDock` concentra navegação e conteúdo para Lote, Contas, Extrato, Carteira, Empreendimentos, Região, NPCs, Leilões, Gazeta, Banco, Equipe e Governança, com cache de instâncias para evitar recriação perceptível ao alternar abas; a Central de Gestão não ocupa mais aba lateral e abre por popup pelo botão Gestão do HUD. A página Equipe da Central já abre detalhes, contrata/demite profissionais, exibe nome civil, retrato, custo mensal, bônus e alertas de requisito operacional. `NPCDetailDialog` também exibe retrato na ficha de cada NPC. `PortfolioPanel`/aba `Carteira` é dedicada a papéis/ações, valor em carteira, dividendos mensais e catálogo disponível; `InvestmentMarketDialog`/Bolsa Imperial mostra no resumo superior uma tabela rolável com cabeçalho, todos os papéis possuídos, valor/dividendo mensal individual e totais da carteira; `VentureReturnsPanel`/aba `Empreendimentos` lista cada imóvel/negócio construído com bruto mensal, custo mensal total (utilidades + IPTU), líquido, categoria, bairro, lote, maturidade e demanda, deixando o Dashboard responsável apenas pelo agregado geral. `LeftDock` e `RightDock` são gavetas recolhíveis, preservam nodes/dados ao fechar, escondem o fundo lateral quando recolhidos para não criar película sobre o mapa e deixam apenas a seta visível. A legenda fixa do mapa não é exibida no runtime enquanto não existir correspondência visual clara entre cores, marcadores e filtros; em vez disso, o `MapModeSelector` expõe apenas Propriedade, Bairro, Obras e Gestão na barra principal. Contas, Extrato, Carteira, Empreendimentos, Região, Gazeta, NPCs e Leilões foram ajustados para layout responsivo no `RightDock`; `BillsPanel` evita refresh duplicado, pagamento unitário remove só o item pago, preserva widgets pendentes em listas longas, atualiza o resumo por cache e `Pagar Todas` usa regra do backend para priorizar contas mais antigas e menores quando o caixa é limitado; o painel regional usa cabeçalho fixo de colunas, rolagem apenas nas linhas e botão `Ver` que abre popup com leitura detalhada do bairro, mantendo `Focar no mapa` como ação separada; cenas de Carteira, Empreendimentos, NPCs e Leilões têm script no nó raiz validado por teste. A seleção de lote abre `LotInfoPanel` via `UIManager.open_lot_panel()` e `PanelRegistry`, expandindo o `RightDock` se necessário; `LotInfoPanel`/`LotPanelViewModel` exibem bruto, custo total e líquido do ativo atual quando o lote já possui construção, sem misturar com o dropdown de nova obra. `GovernanceDetailDialog` abre popup institucional para órgãos do Governo Imperial clicados no mapa e pelo atalho do painel Gov. `StrategicLandmarkDetailDialog` abre popup central para marcos estratégicos não governamentais clicados no mapa, explicando o que o bloco representa e sua função territorial. `AuctionDetailDialog` exibe contador regressivo e decisão do vendedor em vendas privadas, com `Aceitar lance`/`Recusar venda` visíveis ao jogador vendedor e habilitados somente no estado correto. `ManagementCenterDialog` tem percurso integrado validado para abas Contas, Leilões, Banco, Carteira, Empreendimentos, Equipe, Governo, Região e NPCs, incluindo abertura dos popups de contas, bolsa, profissional, governo, NPC e leilão; os popups centrais de Gestão de Contas, Bolsa Imperial, Governo Imperial, Marco Estratégico e Detalhes de Leilão também ancoram o conteúdo na janela inteira para evitar área cinza vazia. `NPCPanel` e `NPCPanelViewModel` derivam o rótulo do nível pelo `Participant`, então Ouro usa nível numérico 5 e mantém badge/cor dourada. `MainHUD.tscn`, `main_hud.gd`, `PanelManager`, `PanelTab` e cenas temporárias de layout foram removidos do projeto ativo. Suíte focada `test_ui_panels.gd` validada com 74/74 testes e 448 asserts; recorte combinado de profissionais/painéis/UIManager validado com 117/117 testes e 779 asserts. O comparativo `docs/referencias/comparativo_monopoly_tycoon_ip.md` define a régua mínima para visões, navegador, comparação de jogadores e painéis contextuais. Ainda sem gráficos avançados, relatórios completos, manual progressivo, filtros avançados de mapa e telas dedicadas para concessões. |
| 23 | Finais, Vitória e Game Over | Não implementado | Apenas documentação. |
| 24 | Multiplayer Futuro | Não implementado | Apenas referência oficial futura. |

Nota 2026-05-31 — refinamento 22A.1.13: `TopBar` e `BottomStatusBar` passaram a usar indicadores compactos com ícones e rótulos legíveis; `DashboardPanel` passou a exibir status/alertas e ação sugerida nos cards estratégicos; `LotInfoPanel` foi organizado em blocos de Identificação, Situação, Vocação e Ações com ação sugerida. Suíte focada de painéis/dashboard validada com 47/47 testes e 296 asserts.

Nota 2026-05-31 — limpeza 22A.1.14: `MainHUD.tscn` e `main_hud.gd` foram removidos após confirmação de que não eram instanciados no runtime principal e não tinham chamadas ativas fora de testes/documentos históricos. `test_full_screen_functions.gd` agora valida que o legado permanece removido. Suíte GUT completa validada com 168/168 testes e 855 asserts.

Nota 2026-05-31 — limpeza 22A.1.15: `PanelManager`, `PanelTab`, `test_label.tscn`, `test_minimal.tscn` e a suíte antiga `test_panel_interaction.gd` foram removidos após auditoria confirmar que não participavam do runtime 22A. `LotInfoPanel` perdeu a ponte `panel_manager_ref`. Suíte GUT completa validada com 159/159 testes e 825 asserts.

Nota 2026-05-31 — refatoração Módulo 3.1: regras territoriais de mapa/lotes/UPT extraídas para `scripts/map/map_state.gd`. `GameState` mantém a fachada pública e coordena eventos, save/load e integração com população/leilões/construções, sem concentrar a lógica interna do Módulo 3. Suíte GUT completa validada com 160/160 testes e 840 asserts.

Nota 2026-05-31 — refatoração Módulo 13.1: regras de estado do leilão público imperial extraídas para `scripts/core/auction_processor.gd`. `GameState` mantém a fachada pública e coordena participante, caixa, limite operacional, eventos, mapa, NPCs e UI. Adicionado teste direto de transições do `AuctionProcessor`. Suíte focada `test_balance_data.gd` validada com 23/23 testes e 164 asserts; suíte GUT completa validada com 161/161 testes e 850 asserts.

Nota 2026-05-31 — refatoração Módulo 4.1: regras de compra de lote, ativo de terreno, construção instantânea e início de obra extraídas para `scripts/core/terrain_processor.gd`. `GameState` mantém a fachada pública e coordena mapa, participantes, eventos, recálculo de população/receita, NPCs e UI. `ConstructionProcessor.create_building_asset()` foi exposto como API pública. Adicionado teste direto de compra/início de obra no `TerrainProcessor`. Suíte focada de terrenos/leilões/ciclo validada com 37/37 testes e 254 asserts; suíte GUT completa validada com 162/162 testes e 858 asserts.

Nota 2026-05-31 — refatoração Módulo 1.2: fechamento mensal financeiro extraído para `scripts/core/monthly_cycle_processor.gd`. `GameState.advance_day()` continua como orquestrador fino da virada mensal, emitindo eventos e coordenando população, receita, bancos, governança, NPCs, autosave e UI. Adicionado teste direto do `MonthlyCycleProcessor` e isolamento de testes de mapa/NPC contra estado global já alterado. Suíte focada de núcleo/terrenos/leilões/ciclo validada com 38/38 testes e 268 asserts; suíte GUT completa validada com 163/163 testes e 863 asserts.

Nota 2026-05-31 — avanço visual Módulo 3.10: `map_generator.gd` passou a desenhar guias territoriais iniciais de costa, rio, porto e aeroporto. `lot.gd` passou a usar camadas visuais por lote: cor base por vocação, faixa de classe, marcador de status, barra UPT e marcador de dono/participante. O mapa se atualiza por eventos de compra, construção, leilão e estado visual. Suíte focada de mapa/ciclo validada com 38/38 testes e 267 asserts; suíte GUT completa validada com 164/164 testes e 876 asserts.

Nota 2026-05-31 — decisão visual Módulo 3.10/22A: a legenda fixa `MapLegend` foi removida do runtime e dos arquivos ativos porque a relação entre cores/marcadores e o mapa real ainda não estava clara para o jogador. O teste do `Main` agora garante que a legenda fixa não aparece sem correspondência visual clara. Suíte focada UI validada com 12/12 testes e 175 asserts.

Nota 2026-05-31 — ajuste de ruído Módulo 21: `NotificationManager` deixou de assinar `day_started`, removendo o toast recorrente de "Novo dia" durante aceleração. O evento de núcleo continua disponível para HUD/status/ciclo. Adicionado teste de regressão garantindo que `day_started` não gera notificação. Suíte focada `test_ui_panels.gd` validada com 37/37 testes e 138 asserts.

Nota 2026-05-31 — plano e modo visual Módulo 3.10: criado `docs/submodulos/mapa/plano_implementacao_mapa_visual.md` com o plano de 6 passos do mapa. Implementado o passo 1: modo padrão `ownership` por propriedade/status, escondendo faixas de classe, UPT e dono no modo padrão para reduzir ruído. `map_generator.gd` mantém `current_visual_mode` e `lot.gd` alterna modos `ownership`, `vocation`, `class`, `upt` e `activity`. Suíte focada mapa/ciclo validada com 38/38 testes e 277 asserts.

Nota 2026-05-31 — controle visual Módulo 3.10/22A: criado `MapModeSelector` no HUD com modos Propriedade, Vocação, Classe, UPT e Obras. O controle chama o mapa real por `set_visual_mode()` e substitui a antiga legenda fixa por uma interação que altera a leitura territorial. Suíte focada 22A validada com 13/13 testes e 186 asserts; suíte focada painéis/dashboard validada com 50/50 testes e 324 asserts.

Nota 2026-05-31 — regra territorial Módulo 3.6: reforçada e implementada a regra de que expansão territorial acontece bairro por bairro. Mapas em partes representam visão expandida da cidade, mas o gameplay desbloqueia bairros/regiões individuais e libera cerca de 25% da UPT do bairro por vez, começando pelos lotes piores e mais baratos. Suíte GUT completa validada com 167/167 testes e 904 asserts.

Nota 2026-05-31 — planejamento executável Módulo 3.6/3.7: adicionados `region_adjacency.csv` e `region_unlock_rules.csv` para conectar bairros e registrar projetos/requisitos de desbloqueio por maturidade, ponte, parque, transporte, saneamento, logística, turismo e reputação institucional. A regra continua liberando 25% da UPT do bairro alvo por rodada. Adicionado documento de apoio `docs/submodulos/mapa/11_desbloqueio_bairros_projetos.md`. Suíte focada `test_balance_data.gd` validada com 27/27 testes e 314 asserts; suíte GUT completa validada com 169/169 testes e 1041 asserts.

Nota 2026-05-31 — implementação Módulo 3.6/3.7: criado `scripts/map/region_unlock_processor.gd` para avaliar projetos disponíveis, iniciar projetos e processar conclusão diária sem concentrar regra no `GameState`. `GameState` agora carrega `region_adjacency.csv`/`region_unlock_rules.csv`, persiste `map.region_unlock_projects`, expõe fachadas públicas e emite `region_unlock_project_started`, `region_unlocked` e `regional_infrastructure_updated`. Suíte focada `test_balance_data.gd` validada com 29/29 testes e 325 asserts; suíte GUT completa validada com 171/171 testes e 1052 asserts.

Nota 2026-05-31 — UI Módulo 3.6/22A: `RegionalInfoPanel` passou a exibir a seção "Expansão territorial" com projetos disponíveis, origem, destino, requisito, custo, duração, percentual de UPT liberada e botão de início. O botão chama `GameState.start_region_unlock_project()` e atualiza o painel por eventos `region_unlock_project_started`/`region_unlocked`. Suíte focada `test_ui_panels.gd` validada com 39/39 testes e 144 asserts; suíte GUT completa validada com 173/173 testes e 1058 asserts.

Nota 2026-05-31 — visual Módulo 3.6/22A: o mapa passou a refletir a expansão territorial pelo modo `expansion` no `MapModeSelector`. `RegionUnlockProcessor` calcula estados visuais por bairro, `GameState` expõe a fachada `get_region_expansion_visual_state()`, `Lot.gd` pinta origem/projeto disponível/projeto ativo/desbloqueado e `MapGenerator` atualiza por eventos `region_unlock_project_started`, `region_unlocked` e `regional_infrastructure_updated`. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 104 asserts; suíte focada `test_ui_manager_22a.gd` validada com 13/13 testes e 189 asserts; suíte GUT completa validada com 173/173 testes e 1067 asserts.

Nota 2026-05-31 — início por bairro Módulo 3.6: `MapState` deixou de liberar os primeiros lotes por índice do grid e passou a iniciar pelo bairro mais barato por classe/preço/demanda. O primeiro núcleo jogável é `Nova Esperança`, com mínimo de 3 lotes liberados. A expansão `Nova Esperança -> Parque dos Coqueiros` usa a mesma régua de 25%, sem exigência legada de 50%. Suíte focada `test_balance_data.gd` validada com 29/29 testes e 328 asserts; suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 105 asserts; suíte GUT completa validada com 173/173 testes e 1075 asserts.

Nota 2026-05-31 — UPT v0.2 Módulo 3: a régua ativa do mapa passou de 6.000 para 11.000 UPT, com fórmula `percentual_do_mapa = UPT_ocupada / 11000 * 100`. Criado `region_upt_distribution.csv` com distribuição assimétrica dos 22 bairros, totalizando 11.000 UPT, 845 lotes jogáveis e 540-680 construções finais esperadas. `GameState.calculate_map_share_percent()` agora usa a nova referência e `upt.csv` foi recalculado. A regra de início pelo bairro mais barato permanece vigente. Suíte focada `test_balance_data.gd` validada com 30/30 testes e 382 asserts; suíte GUT completa validada com 174/174 testes e 1129 asserts.

Nota 2026-05-31 — densidade visual do mapa Módulo 3.10: a grade operacional do mapa saiu de 16x16/8x8 histórico para 32x27, criando 864 células/lotes visuais. `GameState` carrega `region_upt_distribution.csv` e injeta `playable_lots_reference` nos bairros; `MapState` usa essa referência para distribuir blocos contíguos proporcionais aos 845 lotes jogáveis planejados na UPT v0.2. A UPT continua unidade abstrata inteira; não foi convertida para 0,01/0,001 para evitar impacto em economia, ocupação e desbloqueio. Suíte focada `test_balance_data.gd` + `test_full_screen_functions.gd` + `test_ui_manager_22a.gd` validada com 57/57 testes e 744 asserts; suíte GUT completa validada com 178/178 testes e 1215 asserts.

Nota 2026-05-31 — performance visual Módulo 3.10: `MapGenerator` passou a reconstruir `RegionOverlays` sob demanda. Atualizações de lote no modo padrão `ownership` apenas marcam a camada de bairro como pendente; as molduras/rótulos são recriados quando o jogador entra em `region` ou `expansion`. Isso reduz trabalho visual no fluxo principal da grade 32x27. Suíte focada `test_full_screen_functions.gd` + `test_ui_manager_22a.gd` validada com 26/26 testes e 302 asserts.

Nota 2026-06-01 — leitura territorial Módulo 3.10: `RegionUnlockProcessor.get_region_visual_states()` passou a diferenciar estágios de bairro para o modo `expansion`: `blocked`, `preview`, `partial`, `mature`, `project_source`, `project_available`, `project_active` e `unlocked`. `Lot.gd` e `MapGenerator` usam esses estados para cor, marcador e rótulo de bairro. Os rótulos de `RegionOverlays` passaram para linha única com nome, liberados/total e estágio curto para evitar corte vertical dos nomes. Suíte focada `test_balance_data.gd` validada com 32/32 testes e 449 asserts; suíte focada `test_full_screen_functions.gd` + `test_ui_manager_22a.gd` validada com 26/26 testes e 302 asserts; suíte GUT completa validada com 179/179 testes e 1222 asserts.

Nota 2026-06-01 — navegação do jogador no mapa Módulo 3.10/22A: `main.gd` deixou de manter a câmera como contemplação fixa e passou a oferecer navegação operacional: clique esquerdo seleciona lote, botão do meio arrasta/pan, botão direito gira, roda aproxima/afasta, `W/A/S/D` ou setas movem, `Q/E` giram, `F` foca o lote selecionado e `Home` retorna ao centro. Adicionado teste de regressão garantindo alteração de foco, zoom, rotação e foco no lote selecionado. Suíte focada `test_ui_manager_22a.gd` validada com 14/14 testes e 200 asserts; suíte GUT completa validada com 180/180 testes e 1233 asserts.

Nota 2026-06-01 — documentação Módulo 3.12: criado o submódulo operacional `docs/submodulos/mapa/12_sistema_navegacao_mapa.md` para separar navegação de câmera/seleção/foco do mapa visual geral. A árvore oficial continua com 24 módulos; este submódulo pertence ao Módulo 3 e se integra ao Módulo 22.

Nota 2026-06-01 — navegação territorial Módulo 3.12/22A: `RegionalInfoPanel` passou a exibir botão `Ver` por bairro e emitir `region_navigation_requested`. `Main` consome o evento, ativa o modo visual `region` e centraliza a câmera no bairro usando `MapGenerator.get_region_center()`. O mapa deixa de depender só de contemplação/seleção de lote e ganha navegação bairro -> câmera a partir do painel regional. Suíte GUT completa validada com 181/181 testes e 1247 asserts.

Nota 2026-06-01 — seleção de lotes construídos Módulo 3.10: `Lot.gd` ajustou o footprint visual das construções para respeitar `lot_size` na grade 32x27 e elevou a colisão do lote até a altura do prédio. Isso evita que casas invadam lotes vizinhos e permite selecionar lote construído clicando sobre a construção. Suíte GUT completa validada com 181/181 testes e 1247 asserts.

Nota 2026-06-01 — inspeção próxima Módulo 3.10/3.12: lotes construídos selecionados agora aplicam destaque azul também no prédio, não apenas na base do lote. O zoom mínimo da câmera foi reduzido para permitir aproximação real da construção, e o `Camera3D.near` foi ajustado para inspeção próxima sem corte visual precoce. Suíte GUT completa validada com 181/181 testes e 1247 asserts.

Nota 2026-06-01 — modos de navegação Módulo 3.12/22A: `main.gd` passou a expor navegação em três modos: `strategic` para cockpit territorial, `neighborhood_inspection` para foco em bairro e `street_inspection` para inspeção próxima de lote/construção. O botão `Ver` do painel regional entra em inspeção de bairro; zoom forte, `F` e `I` entram em inspeção próxima do lote selecionado. Esta etapa ainda não é navegação estilo Google Maps por dentro das ruas; essa evolução fica registrada como pendência do Submódulo 3.12. Suíte focada `test_ui_manager_22a.gd` validada com 14/14 testes e 211 asserts; suíte GUT completa validada com 195/195 testes e 1452 asserts; pytest validado com 20/20 testes.

Nota 2026-06-01 — performance do BillsPanel Módulo 22A/1: o pagamento unitário de conta pendente deixou de reconstruir toda a lista e passou a remover apenas o widget da conta paga, atualizando resumo e botão de rodapé por cache local. O domínio também deixou de fazer cópia profunda do participante inteiro em `Participant.pay_pending_bill()`, copiando apenas a estrutura necessária de contas/ledger. `DashboardPanel`, `FinancialStatementPanel` e `BackendModulePanel` ignoram eventos `bills_paid` com `payment_mode=single`, evitando refresh pesado quando a ação foi apenas pagar uma conta específica. `RightDock` cacheia instâncias de painéis do lado direito, evitando recriação do `BillsPanel` ao alternar abas. O botão `Pagar Todas` usa a regra de domínio em `Participant.pay_pending_bills()`: tenta pagar contas mais antigas primeiro e, dentro do mesmo mês/ano, valores menores primeiro; se o caixa não cobre uma conta, ela permanece pendente e as próximas que couberem ainda podem ser pagas. Essa regra vale para jogador e NPCs. Suíte focada `test_core_systems.gd` + `test_ui_panels.gd` + `test_ui_manager_22a.gd` validada com 77/77 testes e 518 asserts; suíte focada de painéis/dashboard validada com 57/57 testes e 379 asserts; suíte GUT completa validada com 198/198 testes e 1476 asserts.

Nota 2026-06-02 — separação Carteira/Empreendimentos Módulo 22A/4/8/12: `PortfolioPanel` ficou dedicado à aba `Carteira`, exibindo papéis/ações possuídos, valor em carteira, dividendos mensais e catálogo disponível do Módulo 12. `VentureReturnsPanel` ficou dedicado à aba `Empreendimentos`, entre Carteira e Região, listando imóveis e negócios construídos com bruto mensal, custo mensal total (utilidades + IPTU), líquido mensal, categoria, bairro, lote, maturidade e fator de demanda. `LotInfoPanel` e `LotPanelViewModel` também foram ajustados para exibir os dados financeiros do ativo já construído quando o lote possui construção, evitando que a opção selecionada no dropdown de nova obra contamine bruto/custo/líquido do lote atual. Eventos `stock_purchased` e `stock_sold` foram registrados no `EventCatalog` para deixar a Carteira pronta para a futura compra/venda transacional sem warnings no `EventBus`. Suíte focada `test_ui_panels.gd` validada com 47/47 testes e 197 asserts; suíte focada de painéis/dashboard validada com 61/61 testes e 419 asserts; suíte GUT completa validada com 202/202 testes e 1516 asserts.

Nota 2026-06-04 — Bolsa Imperial Módulo 12/22A: `InvestmentProcessor` passou a concentrar compra, venda, consolidação de posição, valor de mercado e dividendos mensais de ações. `GameState` ficou apenas como fachada fina para consulta e execução das ordens do jogador. A aba `Carteira` ganhou botão **Bolsa Imperial**, abrindo popup central com análise do papel, posição atual, simulação de ordem, compra e venda. Ordens aprovadas debitam/creditam caixa, atualizam ativos `stock`, registram transações e emitem `stock_purchased`/`stock_sold`. A contagem oficial da validação atual fica centralizada em `02_godot_project/ip---imperio-patrimonial/README_TESTS.md`.

Nota 2026-06-05 — papéis e concessões respondem à cidade Módulo 10/12/13: `InvestmentProcessor` passou a calcular métricas urbanas a partir de lotes construídos, tipos de prédio, população regional, demanda comercial, empregos, consumo de utilidades e renda dos ativos. O refinamento separa a carga econômica de energia, água, saneamento, telecom, gás e coleta por perfil de uso residencial, comercial e turístico, gerando estimativa tarifária, custo, margem, risco de falha e pressão de fiscalização. `GameState` usa esse catálogo dinâmico para Bolsa Imperial, resumo de carteira, compra/venda e atualização mensal de ativos `stock`/`concession`, permanecendo apenas como orquestrador. Papéis de energia, água/saneamento, telecom, gás, coleta, shoppings, turismo, logística, bancos e seguros variam preço e dividendos conforme a cidade cresce; `GASI3` e `COLE3` completam a cobertura dos serviços essenciais já implementados no catálogo de concessões. Concessões de energia, água/saneamento, telecom, gás e coleta usam valor/lance/receita/custo/lucro dinâmicos no leilão e no ativo final, preservando carga, tarifa, risco e fiscalização no ativo arrematado. A Bolsa Imperial também exibe o preço médio comprado na análise/posição quando o jogador possui o papel. Em seguida, a base de `stocks.csv` foi recalibrada por referência setorial brasileira e o multiplicador dinâmico de dividendos foi suavizado, mantendo crescimento por cidade/população/negócios sem inflar os yields no início e meio do jogo. Suíte GUT completa validada com 261/261 testes e 2073 asserts; recorte `test_investment_processor.gd` + `test_balance_data.gd` validado com 59/59 testes e 679 asserts após a recalibragem.

Nota 2026-06-05 — vendas diárias de comércios Módulo 1/6/8: `AssetRevenueProcessor` passou a identificar negócios comerciais com `operation_regime` `day_business` ou `essential_business` e lançar entrada diária de caixa em `GameState.advance_day()`, usando 1/30 da receita mensal recalculada por demanda/maturidade. O ciclo mensal continua gerando competência para impostos, custos e relatórios, mas `MonthlyCycleProcessor` recebe uma receita de caixa mensal separada para excluir a parte já recebida diariamente e evitar duplicidade. A regra vale para jogador e NPCs. Suíte GUT completa validada com 264/264 testes e 2090 asserts.

Nota 2026-06-05 — detalhes regionais Módulo 6/22A: o botão `Ver` da aba Região deixou de acionar foco direto no mapa e passou a abrir `RegionDetailDialog`, com população, capacidade residencial, ocupação, média salarial estimada, faixa econômica, empregos, demanda comercial/serviços, UPT, lotes, crescimento, degradação e acesso viário. A média salarial parte de R$ 1.621,00 no Ano 1, reajusta 8% ao ano para renda mínima e 4% ao ano para rendas maiores, mantendo variação por classe, ocupação, demanda e crescimento. O foco de câmera continua disponível dentro da janela pelo botão `Focar no mapa`. Suíte focada `test_ui_panels.gd` validada com 70/70 testes e 427 asserts; suíte GUT completa validada com 265/265 testes e 2101 asserts.

Nota 2026-06-05 — valorização imobiliária Módulo 4/6/8: `RealEstateValuationProcessor` passou a ser o domínio próprio para recalcular `market_value` de terrenos e prédios físicos com base em população local, ocupação, demanda comercial/serviços, crescimento urbano, empregos, degradação e teto por classe do bairro. O aluguel-base acompanha o `valuation_factor`, preservando a regra de aluguel já estabelecida em vez de trocar a economia inicial por um percentual novo. `AssetRevenueProcessor` consome esse resultado para receita/custos, e `GameState.recalculate_asset_revenues_from_regional_demand()` segue como orquestrador: delega cálculo aos processors, aplica atualizações em lotes/participantes e inclui terrenos na contagem de ativos recalculados. Suíte focada `test_investment_processor.gd` + `test_balance_data.gd` validada com 61/61 testes e 696 asserts; suíte GUT completa validada com 266/266 testes e 2109 asserts.

Nota 2026-06-05 — resumo de carteira na Bolsa Imperial Módulo 12/22A: o painel superior de `InvestmentMarketDialog` passou a listar todos os papéis possuídos pelo jogador em tabela com cabeçalho e rolagem vertical, com ticker, nome da empresa, quantidade, valor atual, dividendo mensal individual e preço médio. A linha de resumo mantém caixa, soma do valor em papéis, soma dos dividendos mensais, quantidade usada do limite, empresas na carteira e catálogo disponível. Suíte focada `test_ui_panels.gd` validada com 71/71 testes e 435 asserts; suíte GUT completa validada com 267/267 testes e 2117 asserts.

Nota 2026-06-05 — venda privada Módulo 13/22A: `AuctionDetailDialog` passou a mostrar contador regressivo da venda privada e os botões `Aceitar lance`/`Recusar venda` para o vendedor jogador. Durante o prazo, os botões ficam visíveis e desabilitados, deixando claro que ainda há tempo restante; quando o leilão chega a `awaiting_seller_decision`, a mesma popup habilita a decisão e usa as fachadas existentes `accept_private_sale_auction()`/`reject_private_sale_auction()`. Suíte focada `test_ui_panels.gd` validada com 72/72 testes e 444 asserts; suíte GUT completa validada com 268/268 testes e 2126 asserts.

Nota 2026-06-05 — escada de contadores Módulo 17: `professional_types.csv` foi alinhado ao documento de contadores. `contador_n2` passou a exigir nível 3, `contador_n3` passou a exigir nível 5 e `escritorio_contabilidade` também passou a exigir nível 5. Para não deixar N3/escritório inacessíveis, `Participant.LEVEL_GOLD` e `progression_rules.json` também passaram a tratar Ouro como nível numérico 5; `NpcCatalog` mantém 12 NPCs ativos para nível 5. O JSON de balanceamento foi regenerado e `test_professionals.gd`/`test_participants.gd` ganharam regressão para bloquear N2/N3 antes da hora, liberar N3/escritório no nível 5 e travar Ouro como nível 5. Suíte focada `test_participants.gd` + `test_professionals.gd` validada com 40/40 testes e 175 asserts; recorte combinado profissionais/painéis/UIManager validado com 115/115 testes e 775 asserts; suíte GUT completa validada com 270/270 testes e 2137 asserts.

Nota 2026-06-05 — CI e regressões de governança NPC Módulos 1/14/15: adicionado `.github/workflows/ci.yml` para executar contratos CSV/JSON, Pytest e suíte GUT em push/PR. A cobertura também passou a cravar que NPC `bloqueado` ou `falido` não inicia leilões, crédito, concessões ou compra de papéis, e que `GovernanceProcessor.process_monthly_governance()` escala estado legal de NPC por conta atrasada. Suíte focada `test_participants.gd` + `test_core_systems.gd` validada com 44/44 testes e 282 asserts; suíte GUT completa validada com 273/273 testes e 2157 asserts; Pytest validado com 22/22 testes.

Nota 2026-06-05 — badge Ouro dos NPCs Módulo 14/22A: `NPCPanel` e `NPCPanelViewModel` deixaram de mapear nível 4 como Ouro em tabelas locais e passaram a usar as constantes e nomes oficiais do `Participant`. NPCs com `LEVEL_GOLD == 5` agora exibem badge `Ouro` e cor dourada no painel de oponentes. Suíte focada `test_ui_panels.gd` validada com 74/74 testes e 448 asserts.

Nota 2026-06-05 — contrato de dados de balanceamento Módulo 1: `scripts/tools/csv2json.py` ganhou conversão em memória e modo `--check`, permitindo validar se os JSONs gerados continuam sincronizados com os CSVs canônicos sem regravar arquivos. `tests/test_balance.py` agora declara schemas mínimos para os 22 CSVs de `data/balance`, valida que o espelho Godot em `res://data/balance/` está idêntico à raiz e compara semanticamente cada `data/balance/json/*.json` com o resultado gerado pelo conversor. O ajuste expôs divergência real em `governance_rules.csv`, corrigida no espelho Godot, e atualizou a simulação Python de dividendos para a carteira recalibrada atual. Validações: `python3 scripts/tools/csv2json.py --batch --check` com 22/22 JSONs atualizados; `.venv/bin/python -m pytest -q` com 22/22 testes.

Nota 2026-06-04 — refatoração Módulo 13.2: `AuctionFlowProcessor` passou a concentrar validação de lance com participante/caixa/limites e liquidação de leilão público, concessão e venda privada. `AuctionProcessor` permanece responsável por estado, prazos e transições de leilão; `GameState` ficou como fachada fina para buscar participantes/lotes, aplicar resultados e emitir eventos. A contagem oficial da validação atual fica centralizada em `02_godot_project/ip---imperio-patrimonial/README_TESTS.md`.

Nota 2026-06-01 — Gazeta e notificações Módulo 20/21: notícias da Gazeta passaram a carregar o metadado `toast_visible`. O gatilho de construção concluída publica a notícia no jornal com `toast_visible=false`, preservando o histórico da Gazeta sem criar toast genérico duplicado. O toast visível continua vindo do evento direto `building_constructed`, com participante e lote. Suíte focada `test_ui_panels.gd` validada com 42/42 testes e 160 asserts; suíte GUT completa validada com 197/197 testes e 1467 asserts.

Nota 2026-06-01 — malha viária funcional Módulo 3.7/3.10: criado `road_infrastructure.csv` com `road_access`, `street_quality`, `main_access`, tipos de via e `logistics_access` por bairro. `GameState` carrega e injeta os dados como fachada fina; `MapState` propaga os campos para lotes e calcula fatores territoriais derivados; `MapGenerator` cria `RoadLayer` com ruas locais, avenidas, estrada costeira, ponte/acesso, corredor logístico e via portuária. As ruas são infraestrutura visual não clicável nesta fase. Suíte focada `test_balance_data.gd` + `test_full_screen_functions.gd` validada com 46/46 testes e 588 asserts; suíte GUT completa validada com 182/182 testes e 1266 asserts; pytest validado com 20/20 testes.

Nota 2026-06-01 — densidade UPT v0.3 Módulo 3.10: a régua de lotes por bairro foi ampliada para deixar o jogo menos comprimido. Bairros comuns passam a operar em torno de 70 a 100 lotes, enquanto bairros portuários, turísticos, premium e centrais progridem acima disso. `region_upt_distribution.csv` mantém 11.000 UPT totais, mas passa para 1.990 lotes jogáveis planejados e 1.250-1.590 construções finais esperadas. A grade visual foi ajustada para 50x40, com 2.000 células, preservando início pelo bairro mais barato e liberação de 25% por rodada. Suíte focada `test_balance_data.gd` + `test_full_screen_functions.gd` + `test_ui_manager_22a.gd` validada com 60/60 testes e 836 asserts; suíte GUT completa validada com 182/182 testes e 1309 asserts; pytest validado com 20/20 testes.

Nota 2026-06-01 — quadras e LOD visual Módulo 3.10/3.12: adicionado `QuadraLayer` em `MapGenerator`, agrupando visualmente lotes em quadras de 4x4 sem criar domínio econômico novo nem tocar no `GameState`. `Main` informa a distância de câmera ao mapa; `MapGenerator` decide o nível `far`/`medium`/`near`; `Lot` exibe ou oculta malha, prédio e marcadores conforme o zoom. Visão distante prioriza cidade/quadras e oculta lote individual; visão média mostra quadras/lotes/ruas locais; visão próxima prioriza lote, construção e marcadores do modo ativo. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 143 asserts; suíte focada `test_ui_manager_22a.gd` validada com 14/14 testes e 205 asserts.

Nota 2026-06-01 — submódulo 3.13 Módulo 3: criado `docs/submodulos/mapa/13_organizacao_bairros_quadras.md` para orientar o desdobramento do mapa entre bairro, quadra e lote. A decisão registrada é não criar 22 submódulos de bairro como padrão; bairros seguem parametrizados em CSV/JSON, quadras entram como camada visual/intermediária e fichas específicas de bairro só devem existir como apoio quando houver necessidade real. `GameState` permanece fora de quadra/LOD/estética.

Nota 2026-06-01 — performance incremental Módulo 3.10: `MapGenerator` passou a manter cache de lotes por `lot_id` e atualizar apenas os lotes afetados por compra, obra, conclusão, leilão e progresso diário de construção quando o evento traz `lot_id`, `updated_lots` ou `completed`. `RoadLayer` e `QuadraLayer` deixam de ser recriados em eventos pequenos; rebuild completo fica reservado a carregamento e mudanças territoriais amplas como projeto/desbloqueio regional e infraestrutura. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 147 asserts.

Nota 2026-06-01 — cobertura de bairros bloqueados Módulo 3.10/3.13: `MapGenerator` cria `RegionCovers` para bairros totalmente bloqueados fora do foco e usa streaming/chunk visual para não detalhar a cidade inteira. Quando um bairro recebe foco, seus lotes bloqueados aparecem como lotes individuais em cor de bloqueio, sem cobertura sobre o próprio bairro; fora do foco, lotes bloqueados continuam congelados até liberação territorial. O estado dos lotes continua em `MapState`/dados e `GameState` permanece fora dessa decisão visual. O Dashboard passou a mostrar bairros como progresso liberado/total (`01/22`, `02/22`...), substituindo a leitura enganosa de 22 bairros carregados. Suíte focada `test_full_screen_functions.gd` + `test_ui_manager_22a.gd` validada com 27/27 testes e 367 asserts; suíte GUT completa validada com 197/197 testes e 1471 asserts.

Nota 2026-06-01 — distribuição retangular de bairros Módulo 3.10/3.13: `MapState.get_neighborhood_for_lot()` deixou de distribuir bairros por índice linear comprido e passou a organizar a grade 50x40 em bandas retangulares proporcionais a `playable_lots`. O bairro inicial e os demais bairros passam a ocupar áreas compactas, mais coerentes com quadras e liberação territorial de 25% por recorte de bairro. Suítes focadas validadas: `test_balance_data.gd` com 33/33 testes e 504 asserts; `test_full_screen_functions.gd` com 13/13 testes e 151 asserts.

Nota 2026-06-01 — rótulos contextuais de bairro Módulo 3.10: `RegionOverlays` deixou de criar `Label3D` com nome para todos os bairros. A camada agora rotula apenas o bairro selecionado/atual, origem/projeto ativo e até 3 alvos imediatos de expansão, reduzindo poluição visual sem remover molduras/cor territorial. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 152 asserts.

Nota 2026-06-03 — bairro inicial Módulo 3.10/3.13/22B: o guia `docs/submodulos/mapa/guia_implementacao_bairro_inicial.md` foi concluído e movido para `01_documentacao/historico/guias/20260603_guia_implementacao_bairro_inicial_HISTORICO.md`; o guia ativo passou a ser `docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial.md`. `MapGenerator` passou a criar `NeighborhoodSectorLayer` com setores de liberado/próxima abertura/bloqueado, `NeighborhoodContextLayer` com rótulo contextual do bairro e percentual liberado, e `QuadraLayer` com material por vocação/uso dominante, calçadas, marcações de esquina e miolo visual de quadra. Nos modos `region`/Bairro e `expansion`, `QuadraLayer` permanece visível mesmo em zoom próximo para orientar setor, quadra e desbloqueio territorial. `Lot.gd` diferencia bloqueados dentro do bairro focado sem cobrir o bairro com película e adiciona detalhes procedurais por categoria de construção: residenciais, comerciais, turismo, logística e institucional. `Nova Esperança` recebeu Praça e Ponto de Serviços como marcos não econômicos clicáveis via `StrategicLandmarkDetailDialog`. O guia de órgãos do Governo Imperial no mapa foi concluído e movido para `01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`. Suítes focadas validadas: `test_full_screen_functions.gd` com 13/13 testes e 195 asserts; `test_ui_manager_22a.gd` com 14/14 testes e 222 asserts; `test_ui_panels.gd` com 54/54 testes e 233 asserts.

Nota 2026-06-04 — refinamento de quadras/setores Módulo 3.10/3.13: `QuadraLayerBuilder` deixou de usar apenas quadras visuais fixas 2x2 e passou a alternar blocos 2x2, 3x2 e 2x3 quando o recorte permanece dentro do mesmo bairro. Quadras maiores recebem recortes visuais e miolos deslocados para reduzir aparência de retângulo rígido, sem alterar lotes, UPT, compra, construção ou desbloqueio. `NeighborhoodSectorLayerBuilder` passou a dividir o bairro focado com cortes assimétricos e marcadores de canto, reduzindo a leitura de quatro quadrantes iguais. `RoadLayerBuilder` passou a alternar espaçamentos locais 2/3 por bairro/eixo nos bairros detalhados, evitando que a malha visual continue com cadência regular fixa. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 227 asserts.

Nota 2026-06-04 — assentamento de marcos Módulo 3.10/3.13/22B: `StrategicLandmarkLayerBuilder` passou a tratar `anchor_x`/`anchor_z` como intenção de localização e reposiciona marcos estratégicos, cívicos e governamentais para o miolo de quadra mais próximo da malha local. Praça, Ponto de Serviços e Posto do Governo Imperial em `Nova Esperança` deixam de depender de coordenada livre no retângulo do bairro e são validados contra sobreposição com ruas locais. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 239 asserts.

Nota 2026-06-04 — fachadas alinhadas à malha 2/3 Módulo 3.10/3.13/22B: `Lot.gd` deixou de calcular frente de construção apenas por cadência fixa 2x2 e passou a consultar os mesmos limites locais de `RoadLayerBuilder`. Portas, vitrines, janelas, caminho de acesso e recuo visual agora acompanham a rua real da malha local 2/3; o fallback fixo só permanece para lote sem dados de bairro. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 246 asserts.

Nota 2026-06-04 — organização visual de marcos Módulo 3.10/3.13/22B: `StrategicLandmarkLayerBuilder` reduziu footprint/altura dos marcos locais e `MapGenerator` passou a aplicar visibilidade de marcos por bairro detalhado/focado. Porto Azul, Agência de Concessões e órgãos de outros bairros continuam existindo no estado/catálogo para contexto futuro, mas não aparecem como prédios grandes soltos na cena de `Nova Esperança`. Praça, Ponto de Serviços e Posto do Governo Imperial ficam compactos e não ocupam dois lotes visuais. Suíte focada `test_full_screen_functions.gd` validada com 13/13 testes e 252 asserts.

Nota 2026-06-04 — ciclo institucional de marcos Módulo 3.10/3.13/15/22B: adicionado `StrategicLandmarkProgressProcessor` e persistência em `map.strategic_landmark_projects`. Marcos estratégicos, cívicos e órgãos do Governo Imperial agora passam por planejado -> obra institucional do Império -> concluído/ativo; bairros ativos/desbloqueados iniciam obra de 60 a 90 dias com equipe/canteiro visual, e marcos concluídos ganham ambientação conforme propósito. `GameState.advance_day()` permanece como orquestrador fino, delegando sync/progresso ao processor. Suíte focada `test_full_screen_functions.gd` validada com 14/14 testes e 266 asserts.

Nota 2026-06-04 — ocupação de marcos Módulo 3.10/3.13/22B: `StrategicLandmarkLayerBuilder` passou a assentar Praça, Ponto de Serviços e Posto do Governo Imperial no centro de uma célula/lote visual dentro do miolo de quadra, em vez de centralizar o prédio no bloco 2x2/3x2 inteiro. Os footprints seguem compactos e a suíte focada `test_full_screen_functions.gd` validou a regra com 14/14 testes e 283 asserts.

Nota 2026-06-04 — performance visual Módulo 3.10/3.13/22B: `MapGenerator` passou a cachear bounds por região e a recriar `StrategicLandmarks` apenas em início/conclusão de marco ou mudança territorial, não a cada progresso diário. `StrategicLandmarkLayerBuilder` deixou de instanciar marcos de bairros sem detalhe/foco e `QuadraLayerBuilder` deixou de desenhar quadras de bairros totalmente bloqueados, mantendo esses bairros em `RegionCovers`. Em seguida, `MapGenerator` passou a fazer bootstrap visual em fases: terreno/guias/lotes entram primeiro, e `RoadLayer`, setores, quadras, capas, contexto, marcos e overlays são distribuídos pelos frames seguintes com sinal `visual_bootstrap_completed` para validações que exigem a cena completa. Suíte focada `test_full_screen_functions.gd` validada com 14/14 testes e 277 asserts.

Nota 2026-06-04 — tela inicial de carregamento Módulo 22A/3.10: `Main` passou a exibir uma imagem de cidade em `StartupLoadingLayer` antes de iniciar o bootstrap de UI/mapa. A imagem principal vem de `resources/images/startup_city_333.png` e `resources/images/startup_city_111.png` fica como fallback. A tela é removida quando `MapGenerator.visual_bootstrap_completed` confirma que as camadas urbanas terminaram de montar. Suíte focada `test_ui_manager_22a.gd` validada com 15/15 testes e 231 asserts.

Nota 2026-06-04 — enxugamento do HUD de mapa Módulo 22A/3.10: `MapModeSelector` deixou de expor `Expansão`, `UPT`, `Classe` e `Vocação` como botões principais, mantendo esses modos como API técnica para análises futuras. A barra do jogador agora fica em Propriedade, Bairro, Obras e Gestão; Gestão abre `ManagementCenterDialog` por popup. A aba lateral `Central` foi removida do `RightDock`/`PanelRegistry`, evitando duplicidade. `RegionOverlays` também oculta rótulos grandes no zoom próximo para não cobrir os lotes. Suíte focada `test_ui_manager_22a.gd` validada com 15/15 testes e 231 asserts.

Nota 2026-06-04 — Equipe operacional Módulo 17/22A/1: a página **Equipe** da Central de Gestão deixou de ser apenas leitura e passou a abrir detalhes, contratar e demitir profissionais via `GameState.hire_professional()`/`fire_professional()`, exibindo nome civil, retrato, custos, bônus e pendências de contador/gerente/profissional exigido por ativo. `ProfessionalDetailDialog` mostra retrato, nome civil, função, capacidade, cobertura e efeitos do profissional; `NPCDetailDialog` também passou a exibir retrato na ficha econômica/estratégica. `GameState._process_player_monthly_finances()` refresca os financeiros antes do fechamento mensal, garantindo que custos de equipe entrem no boleto operacional recorrente. `ConstructionProcessor` persiste `required_professional` e `requires_manager` no ativo construído. A UI foi ajustada para fontes 11-14. Suíte focada `test_professionals.gd` + `test_ui_panels.gd` validada com 92/92 testes e 369 asserts.

Nota 2026-06-04 — avanço de dias Módulo 22A/1: o botão `Avançar Dia` do `TopBar` deixou de executar cada clique diretamente no mesmo frame e passou a enfileirar pedidos, consumindo um dia por frame até o limite de 90 dias pendentes. Isso evita travamento perceptível quando o jogador clica repetidamente para passar semanas ou meses e preserva o refresh da data/financeiro por evento. `GameState.advance_day()` direto foi medido com 60 dias em 1,3s no headless; o gargalo estava na interação síncrona da UI. Suíte focada `test_ui_manager_22a.gd` validada com 15/15 testes e 234 asserts.

Nota 2026-06-04 — layout e fluxo de popups Módulo 22A: `ManagementCenterDialog` passou a ancorar painel raiz e margem em `PRESET_FULL_RECT`, normalizar páginas internas com `SIZE_EXPAND_FILL` e diferir o refresh de páginas recém-criadas até elas entrarem na árvore. Isso remove a faixa cinza vazia em popups como Central de Gestão -> NPCs e evita refresh antes de `_ready()` montar os nodes internos. O percurso integrado da Central agora valida todas as abas e os botões/popup principais: Gestão de Contas, Bolsa Imperial, Resumo do Banco, filtros de Leilões, Detalhes de profissional, Detalhes do Governo, Detalhes de NPC e Detalhes de leilão. Em 2026-06-05, o mesmo padrão de raiz full-rect foi aplicado aos popups restantes de Gestão de Contas, Bolsa Imperial, Governo Imperial, Marco Estratégico e Detalhes de Leilão para eliminar áreas cinzas vazias fora do conteúdo. Suíte focada `test_ui_panels.gd` validada com 70/70 testes e 427 asserts; recorte combinado `test_professionals.gd` + `test_ui_panels.gd` + `test_ui_manager_22a.gd` validado com 110/110 testes e 737 asserts.

Nota 2026-05-31 — balanceamento Módulo 1/2: custo de vida mensal foi separado das contas de IPTU e utilidades. `EconomyProcessor.calculate_living_cost()` usa base de R$ 1.621,00, aumento de 30% nos níveis 2 e 3, e aumento de 50% nos níveis 4 e 5. IPTU deixou de usar patrimônio líquido/caixa/renda e passa a usar apenas ativos imobiliários tributáveis via `Participant.calculate_taxable_property_value()`; sem imóvel tributável não há `property_tax`, e ativos com `property_tax_exempt = true` ficam isentos. `BillsPanel` reconhece o tipo `living_cost`. Suíte GUT completa validada com 177/177 testes e 1147 asserts; pytest validado com 20/20 testes.

Nota 2026-05-31 — balanceamento Módulo 4/1: aluguel-caixa residencial atualizado para `1%` do custo de construção ou aquisição como caixa efetivo. Valor de mercado permanece separado para patrimônio, avaliação e IPTU. O aluguel bruto residencial soma aluguel-caixa, utilidades e IPTU repassados ao inquilino; utilidades e IPTU continuam gerando `pending_bills`, então o ganho efetivo após pagamento das contas é o valor da fórmula de 1%. Comércios, hotéis, pousadas e negócios até nível 3 foram separados do conceito de aluguel residencial na nota seguinte. `property_types.csv`, `rent_rules.csv`, `revenues.csv` e JSONs derivados foram atualizados. Suíte GUT completa validada com 177/177 testes e 1149 asserts; pytest validado com 20/20 testes.

Nota 2026-05-31 — balanceamento Módulo 4/10/1: utilidades + IPTU de cada ativo agora têm regra por categoria: residenciais limitam a soma a 55% do aluguel-caixa líquido; comércios, hotéis, pousadas e negócios até nível 3 não usam aluguel residencial e fecham utilidades + IPTU como custo fixo mensal de 70% da base líquida de 1%, ajustada por demanda/sazonalidade quando aplicável. `monthly_cost_rate` dos imóveis foi reduzido para `0.0012`, `property_tax_rate` para `0.0001`, e `GameState`/`AssetRevenueProcessor` aplicam a regra quando demanda, sazonalidade ou maturidade reduzem a base. O ciclo mensal usa `monthly_property_tax` do ativo para manter a conta pendente coerente com o aluguel bruto/custo operacional. Suíte GUT completa validada com 177/177 testes e 1165 asserts; pytest validado com 20/20 testes.

Nota 2026-05-31 — refatoração Módulo 1.3: `GameState.advance_day()` foi reduzido de um bloco monolítico para uma sequência curta de orquestração. O fluxo diário agora delega início/fim do dia, avanço de calendário, progresso de construções, eventos diários, ciclo mensal, finanças mensais, governança mensal e evento `month_processed` para métodos privados menores, mantendo as regras nos processadores já existentes. Suíte focada de núcleo/ciclo/mapa validada com 45/45 testes e 506 asserts; suíte GUT completa validada com 177/177 testes e 1165 asserts.

Nota 2026-05-31 — refatoração Módulo 14.1: o planejamento mensal simples dos NPCs foi extraído para `scripts/npcs/npc_decision_processor.gd` em `NpcDecisionProcessor.plan_simple_monthly_actions()`. O processador decide planos de contratação, construção em lote próprio e entrada em leilão público sem alterar estado. A execução foi extraída para `scripts/npcs/npc_action_executor.gd` em `NpcActionExecutor.execute_simple_monthly_action_plans()`, que aplica os planos via fachada pública do `GameState`. `GameState.process_npc_simple_actions()` caiu para orquestração curta de plano, execução e evento `npc_simple_actions_processed`.

Nota 2026-06-04 — refatoração Módulo 14.2: a execução de rodadas de lances de NPCs em leilões foi extraída para `scripts/npcs/npc_auction_executor.gd`. `NpcDecisionProcessor` segue escolhendo candidato/valor, `NpcAuctionExecutor` calcula contagens ativas e aplica lances via `GameState.place_auction_bid()`, e `GameState.process_npc_auction_bids()` fica como fachada para buscar leilão/sujeito e emitir evento. A contagem oficial de testes fica centralizada em `02_godot_project/ip---imperio-patrimonial/README_TESTS.md`.

## Base documental dos submódulos

Nesta rodada foi criada uma base documental inicial para os submódulos dos módulos 4 a 13 e 15 a 24:

- cada módulo recebeu `docs/submodulos/<modulo>/_index.md`;
- cada item da `ARVORE_DE_MODULOS.md` virou um arquivo individual de submódulo;
- cada submódulo registra objetivo, estado atual, integrações esperadas, pendências e critério de conclusão;
- os arquivos `docs/modulos/*.md` dos módulos 4-13 e 15-24 foram padronizados com responsabilidade, tabela de submódulos, implementação atual, pendências e critério de conclusão.

## Resumo numérico de implementação

| Status | Quantidade |
|---|---:|
| Parcial (MVP) | 18 |
| Não implementado | 6 |
| Completo | 0 |

Nenhum módulo está completo. O projeto está corretamente em fase de MVP: núcleo, mapa, terrenos/construção, dados econômicos, UPT, interface mínima e testes já existem, mas ainda são fatias iniciais.

## O que existe no código

Scripts principais:

- `autoload/game_state.gd`
- `scripts/core/calendar.gd`
- `scripts/core/economy_processor.gd`
- `scripts/core/monthly_cycle_processor.gd`
- `scripts/core/event_bus.gd`
- `scripts/core/persistence.gd`
- `scripts/participants/participant.gd`
- `scripts/main/main.gd`
- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scripts/ui/layout/top_bar.gd`
- `scripts/ui/layout/bottom_status_bar.gd`
- `scripts/ui/layout/left_dock.gd`
- `scripts/ui/layout/right_dock.gd`
- `scripts/ui/lot_info_panel.gd`
- `scripts/ui/regional_info_panel.gd`
- `scripts/ui/gazeta_panel.gd`
- `scripts/ui/bills_panel.gd`
- `scripts/ui/financial_statement_panel.gd`
- `scripts/ui/portfolio_panel.gd`
- `scripts/ui/npc_panel.gd`
- `scripts/ui/auctions_panel.gd`
- `scripts/ui/notification_manager.gd`
- `scripts/gazeta/gazeta.gd`

Addon de testes:

- `addons/gut/` — GUT v9.6.0.

Cenas principais:

- `scenes/main/Main.tscn`
- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scenes/ui/layout/top_bar.tscn`
- `scenes/ui/layout/bottom_status_bar.tscn`
- `scenes/ui/layout/left_dock.tscn`
- `scenes/ui/layout/right_dock.tscn`
- `scenes/ui/LotInfoPanel.tscn`
- `scenes/ui/GazetaPanel.tscn`
- `scenes/ui/BillsPanel.tscn`
- `scenes/ui/FinancialStatementPanel.tscn`
- `scenes/ui/PortfolioPanel.tscn`
- `scenes/ui/NPCPanel.tscn`
- `scenes/ui/AuctionsPanel.tscn`
- `scenes/ui/RegionalInfoPanel.tscn`

Dados principais:

- `data/balance/neighborhoods.csv`
- `data/balance/property_types.csv`
- `data/balance/rent_rules.csv`
- `data/balance/stocks.csv`
- `data/balance/upt.csv`
- `data/balance/costs.csv`
- `data/balance/revenues.csv`
- `data/balance/constructions.csv`
- `data/balance/population_rules.csv`
- `data/balance/occupancy_rules.csv`
- `data/balance/demand_rules.csv`
- `data/balance/urban_growth_rules.csv`
- `data/balance/json/*.json`
- `data/npcs/personalities.json`
- `data/npcs/personality_efficiencies.json`
- `data/npcs/relationship_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/npcs/*.json`
- `data/participants/progression_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/participants/progression_rules.json`

Testes:

- `tests/test_balance.py`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_advanced.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_revenue.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_full_screen_functions.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_ui_manager_22a.gd`

Validações recentes:

- `godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit`
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_full_screen_functions.gd -gtest=res://tests/test_balance_data.gd -gtest=res://tests/test_player_6month_cycle.gd` — 38 testes, 277 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gexit` — 74 testes, 448 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_professionals.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd` — 117 testes, 779 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_balance_data.gd -gtest=res://tests/test_core_systems.gd -gtest=res://tests/test_professionals.gd -gtest=res://tests/test_participants.gd` — 120 testes, 1029 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_full_screen_functions.gd -gtest=res://tests/test_balance_advanced.gd -gtest=res://tests/test_revenue.gd -gtest=res://tests/test_ui_manager_22a.gd -gtest=res://tests/test_participants.gd -gtest=res://tests/test_core_systems.gd -gtest=res://tests/test_bank_processor.gd -gtest=res://tests/test_balance.gd -gtest=res://tests/test_player_6month_cycle.gd -gtest=res://tests/test_balance_data.gd -gtest=res://tests/test_professionals.gd -gtest=res://tests/test_ui_panels.gd` — 165 testes, 888 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd -gexit` — 49 testes, 313 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gdir=res://tests` — 275 testes, 2161 asserts.
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd` — 54 testes, 354 asserts.
- `python3 scripts/tools/csv2json.py --batch --check` — 22 JSONs atualizados.
- `.venv/bin/python -m pytest -q` — 22 testes.
- `git diff --check`
- `python3 -m json.tool spec/entities.json`
- `python3 -m json.tool data/participants/progression_rules.json`

## Próxima prioridade recomendada

Seguir pela ordem do MVP:

1. ✅ Notificações básicas implementadas (NotificationManager, eventos relevantes conectados; `day_started` sem toast).
2. ✅ Governança mínima implementada (governance_processor.gd, multas por atraso, profissionais obrigatórios, escalada de estado legal).
3. Criar profissional mínimo com custo e bônus operacional.
4. Evoluir leilão privado e leilão forçado depois do leilão público básico.
5. ✅ Testes GUT para BillsPanel, FinancialStatementPanel e PortfolioPanel implementados em test_ui_panels.gd.

---
tipo: revisao_balanceamento
status: historico_parcial
projeto: IP — Império Patrimonial
data: 2026-05-31
rodada: 02
versao_upt: 0.2
modulos_relacionados:
  - 3 — Mapa, Regiões e UPT
  - 4 — Terrenos, Imóveis e Construções
  - 5 — Estados Visuais dos Ativos
  - 6 — População, Demanda e Crescimento Urbano
  - 7 — Vocação Regional e Localização
  - 8 — Negócios e Catálogo de Ativos
  - 13 — Leilões Públicos, Privados e Mercado Secundário
  - 14 — NPCs, Personalidades e Estratégias
  - 15 — Sistema de Governança Patrimonial
  - 20 — Gazeta Patrimonial
  - 22 — Interface, Gráficos e Manual do Jogador
substitui_parcialmente:
  - Revisão de Balanceamento — Rodada 01
documento_normativo: parcial
---

# Revisão de Balanceamento — Rodada 02

> Nota de vigência: esta rodada permanece como base histórica da decisão de 11.000 UPT, distribuição assimétrica por bairro e expansão bairro por bairro. A densidade de lotes foi substituída pela régua UPT v0.3 registrada em `docs/modulos/mapa.md`, `docs/submodulos/mapa/03_upt_total_ocupada.md`, `docs/submodulos/mapa/10_mapa_visual.md`, `PAINEL_IP.md` e `11_modulos/ORDEM_DE_IMPLEMENTACAO.md`: mapa 50x40, 1.990 lotes planejados e 1.250-1.590 construções finais esperadas.

## 1. Escopo

Esta revisão atualiza a régua territorial do projeto **IP — Império Patrimonial**, especialmente o balanceamento de **UPT**, bairros, lotes, construções e desbloqueio regional.

A Rodada 01 permanece válida como base histórica do primeiro balanceamento jogável, principalmente nas decisões sobre:

- separação entre custo de construção e valor de mercado;
- caixa inicial;
- aluguel residencial inicial;
- uso de valor de mercado para patrimônio;
- uso de custo de construção para consumo de caixa;
- modelo híbrido entre referência real e progressão jogável.

Esta Rodada 02 altera principalmente a escala territorial do mapa completo.

---

# 2. Decisão principal — UPT v0.2

A referência anterior de **6.000 UPT** fica registrada como histórica.

A nova régua oficial para o mapa completo passa a ser:

```text
Mapa completo: 11.000 UPT
Bairros: 22
UPT econômica/jogável estimada: ±8.500 UPT
UPT estrutural/urbana estimada: ±2.500 UPT
```

A UPT continua sendo uma métrica abstrata de ocupação territorial, não uma medida física real em metros quadrados.

## 2.1 Nova fórmula percentual

A fórmula oficial para calcular ocupação territorial passa a ser:

```
percentual_do_mapa = UPT_ocupada / 11000 * 100
```

## 2.2 Justificativa

A escala de 11.000 UPT oferece melhor distribuição para:

- 22 bairros fictícios;
- áreas verdes;
- praças;
- rios;
- pontes;
- vias principais;
- áreas bloqueadas;
- infraestrutura urbana;
- zonas institucionais;
- áreas turísticas;
- áreas logísticas;
- expansão progressiva por bairros.

A escala anterior de 6.000 UPT era suficiente para protótipo, mas poderia deixar o mapa final apertado demais para representar uma cidade viva, com bairros visualmente distintos e desbloqueios territoriais relevantes.

---

# 3. Nova meta territorial do mapa completo

## 3.1 Meta geral

```
22 bairros
11.000 UPT totais
800 a 900 lotes jogáveis
540 a 680 construções econômicas ativas no late game
```

## 3.2 Proporção recomendada

```
70% a 78% — território econômico/jogável
22% a 30% — infraestrutura, vias, praças, rios, pontes, órgãos, áreas técnicas, parques e reservas
```

Essa proporção evita que o mapa vire apenas uma grade de lotes. O objetivo é que o mapa pareça uma cidade estratégica, com espaços de circulação, respiro visual, infraestrutura e identidade urbana.

---

# 4. Distribuição sugerida por bairro

|Bairro|Papel no mapa|UPT sugerida|Lotes jogáveis|Construções finais esperadas|
|---|---|---|---|---|
|Porto Azul|Porto/logística|620|45|28–34|
|Nova Redinha|Residencial inicial/popular|360|34|22–28|
|Dunas do Sol|Ambiental/turística|420|30|18–24|
|Jardim Potengi|Residencial médio|440|38|26–32|
|Mar Serena|Turística/praia|530|40|26–32|
|Mirante Azul|Alta valorização|480|36|24–30|
|Vale Verde|Verde/residencial|430|34|22–28|
|Rio Claro|Fluvial/conexão|480|38|24–32|
|Lagoa Clara|Lazer/turismo leve|500|38|24–32|
|Alto do Farol|Institucional/turístico|580|42|26–32|
|Centro Imperial|Centro principal|820|60|42–44|
|Jardim das Palmeiras|Bairro inicial|360|32|20–26|
|Bela Enseada|Turística/residencial|510|40|26–34|
|Costa Clara|Costeiro médio|470|36|22–30|
|Praia Bela|Premium/turística|600|42|26–32|
|Vila Atlântica|Turística/residencial|540|40|26–32|
|Morada do Vento|Expansão residencial|430|34|22–28|
|Parque dos Coqueiros|Verde/residencial|460|36|22–30|
|Ponta Dourada|Premium/estratégico|660|44|28–34|
|Nova Esperança|Popular/expansão|380|36|24–30|
|Recanto das Pontes|Conexão/infraestrutura|480|38|24–30|
|Distrito das Dunas|Ambiental/futuro|450|32|18–26|
|**Total**||**11.000**|**845**|**540–680**|

---

# 5. Régua por tipo de bairro

|Tipo de bairro|UPT total|Lotes jogáveis|Construções finais|
|---|---|---|---|
|Inicial/popular|350–420|30–38|20–30|
|Residencial médio|420–500|34–40|24–32|
|Verde/ambiental|420–470|30–36|18–28|
|Turístico|500–620|38–44|26–36|
|Logístico/porto|600–700|40–48|26–38|
|Centro/premium/institucional|650–850|44–60|32–48|

---

# 6. Bairro inicial

Regra vigente: o bairro inicial é escolhido pelo menor custo/menor atratividade estratégica entre os bairros disponíveis, começando pelas áreas mais baratas e piores.

No estado atual do balanceamento, o primeiro núcleo jogável é:

```
Nova Esperança
```

`Jardim das Palmeiras` permanece como bairro inicial planejado no sentido urbano/narrativo, mas não substitui a regra operacional de início pelo bairro mais barato.

## 6.1 Escala de referência para bairro inicial/popular

```
UPT total: 350–420
Lotes jogáveis: 30–38
Construções finais esperadas: 20–30
Lotes liberados no início: 3
Restante liberado por progressão local
```

## 6.2 Distribuição interna sugerida

|Tipo de lote|Quantidade|Capacidade por lote|UPT econômica|
|---|---|---|---|
|Micro|6|1|6|
|Pequeno|8|2|16|
|Médio|8|4|32|
|Grande|6|8|48|
|Estratégico|4|12|48|
|Praças, ruas, arborização, reserva e infraestrutura|—|—|±210|
|**Total aproximado**|**32 lotes**||**±360 UPT**|

## 6.3 Observação importante

Nem toda UPT do bairro deve virar lote econômico. Parte relevante precisa ser reservada para:

- ruas;
- praças;
- calçadas;
- arborização;
- equipamentos urbanos;
- áreas públicas;
- áreas bloqueadas;
- área visual/decorativa;
- infraestrutura de progressão.

---

# 7. Desbloqueio regional por bairro

A expansão do mapa deve ocorrer **bairro por bairro**.

O desbloqueio regional não deve depender apenas de nível ou patrimônio. Ele deve representar necessidades urbanas reais.

## 7.1 Princípio

```
Jogador começa no bairro mais barato
→ desenvolve o bairro
→ amadurece oportunidades locais
→ surge necessidade urbana real
→ jogador, NPCs ou Império viabilizam obra/projeto
→ novo bairro é desbloqueado
```

## 7.2 Tipos de desbloqueio

|Tipo de desbloqueio|Exemplos|Aplicação|
|---|---|---|
|Acesso físico|Ponte, estrada, balsa, túnel|Bairros separados por rio, lagoa ou relevo|
|Transporte urbano|Terminal de ônibus, estação de trem, linha de bonde|Bairros distantes ou populosos|
|Infraestrutura básica|Água, energia, saneamento, drenagem|Áreas residenciais/comerciais novas|
|Infraestrutura verde|Praça, parque, arborização, recuperação ambiental|Bairros verdes, premium ou turísticos|
|Institucional|Autorização do Império, reputação, acordo público|Centro Imperial, áreas nobres e concessões|
|Econômico/populacional|População mínima, demanda, ocupação, UPT usada|Expansão natural do mercado|
|Turístico/logístico|Porto, marina, estrada costeira, aeroporto, ferrovia|Áreas turísticas, industriais ou logísticas|

---

# 8. Regra de maturidade territorial

Evitar exigir que o jogador esgote 100% das possibilidades do bairro atual.

Usar uma régua de maturidade territorial.

## 8.1 Exemplos de gatilhos

Um bairro pode habilitar expansão quando uma ou mais condições forem atendidas:

```
- 70% dos lotes úteis foram comprados ou construídos;
- população regional chegou ao mínimo exigido;
- demanda comercial passou de certo limite;
- UPT econômica ocupada passou de certo percentual;
- jogador concluiu obra-chave;
- NPCs também pressionam por expansão;
- reputação institucional atingiu o mínimo;
- projeto urbano necessário foi construído;
- notícia ou edital do Império foi publicado.
```

## 8.2 Exemplo de fórmula conceitual

```
maturidade_do_bairro =
    ocupação_upt * 0.35
  + população_relativa * 0.25
  + demanda_comercial * 0.15
  + infraestrutura_local * 0.15
  + reputação/institucional * 0.10
```

A fórmula final deve ser calibrada em CSV ou JSON, não hardcoded.

---

# 9. Exemplos de desbloqueio

## 9.1 Nova Esperança → Parque dos Coqueiros

```
Problema: o bairro inicial cresceu, mas precisa de área verde e qualificação urbana.
Projeto: Praça Arborizada / Parque Local.
Requisitos:
- maturidade mínima do bairro inicial;
- caixa suficiente;
- conclusão da obra de arborização;
- ausência de bloqueio grave de governança.
Efeitos:
- desbloqueia Parque dos Coqueiros;
- aumenta atratividade residencial;
- melhora reputação local;
- reduz risco de degradação;
- pode gerar notícia na Gazeta.
```

## 9.2 Rio Claro → Lagoa Clara

```
Problema: existe potencial do outro lado do rio, mas não há acesso urbano.
Projeto: Ponte Rio Claro.
Requisitos:
- reputação institucional mínima;
- caixa ou financiamento;
- aprovação do Império;
- população mínima na região conectada.
Efeitos:
- desbloqueia Lagoa Clara;
- aumenta valor dos bairros conectados;
- cria novo eixo de expansão;
- melhora fluxo regional.
```

## 9.3 Porto Azul → Distrito Logístico/Industrial

```
Problema: o porto existe, mas falta corredor logístico adequado.
Projeto: Avenida Portuária / Terminal de Carga.
Requisitos:
- atividade econômica mínima em Porto Azul;
- investimento em infraestrutura;
- possível concessão ou autorização institucional.
Efeitos:
- desbloqueia área logística;
- melhora negócios de transporte, galpão e distribuição;
- aumenta interesse de NPCs empresariais.
```

## 9.4 Mar Serena → Praia Bela

```
Problema: área turística tem potencial, mas precisa de saneamento e acesso costeiro.
Projeto: Saneamento Costeiro / Estrada da Praia.
Requisitos:
- demanda turística mínima;
- investimento em infraestrutura;
- governança regular;
- ausência de degradação crítica.
Efeitos:
- desbloqueia Praia Bela;
- libera pousadas e hotéis mais rentáveis;
- melhora fator turístico;
- reduz risco ambiental.
```

---

# 10. Impacto nos sistemas do jogo

## 10.1 Mapa

O mapa deixa de ser apenas uma grade de lotes e passa a ser uma estrutura urbana progressiva.

Cada bairro deve possuir:

- `neighborhood_id`;
- nome;
- classe;
- vocação;
- zona;
- UPT total;
- UPT ocupada;
- lotes disponíveis;
- lotes bloqueados;
- projetos de infraestrutura;
- conexões com outros bairros;
- estado de desbloqueio.

## 10.2 Leilões

O Império não deve liberar todos os lotes de um bairro novo imediatamente.

Regra recomendada:

```
Ao desbloquear um bairro:
- liberar poucos lotes inicialmente;
- idealmente 3 lotes públicos;
- começar pelos lotes piores ou menos estratégicos;
- lotes melhores exigem interesse, reputação, edital ou avanço local.
```

## 10.3 NPCs

NPCs podem participar da expansão regional.

Exemplos:

- NPC empresarial pode apoiar terminal, estrada e distrito logístico;
- NPC turístico pode pressionar por acesso à praia;
- NPC institucional pode apoiar obras públicas;
- NPC filantropo pode apoiar parque, escola, hospital ou instituição social;
- NPC agressivo pode tentar comprar lotes antes do jogador;
- NPC conservador pode evitar bairros novos até a demanda estar comprovada.

## 10.4 Gazeta

A Gazeta deve publicar notícias sobre:

- bairro desbloqueado;
- obra de ponte iniciada;
- ponte concluída;
- parque inaugurado;
- estação de trem anunciada;
- edital do Império;
- abertura de novos lotes;
- valorização regional;
- conflito entre NPCs por expansão.

## 10.5 Governança

Alguns bairros devem exigir:

- reputação limpa;
- autorização institucional;
- ausência de multas graves;
- regularidade nas contas;
- acordo com o Império;
- cumprimento de obras mínimas.

## 10.6 População e demanda

A expansão regional deve se conectar com:

- população local;
- ocupação residencial;
- demanda comercial;
- demanda de serviços;
- fluxo regional;
- empregos;
- infraestrutura;
- degradação/recuperação.

---

# 11. Modelo de dados sugerido

## 11.1 `region_unlock_rules.csv`

```
id,region_id,unlock_target,requirement_type,requirement_id,required_value,cost,duration_days,project_type,area_release_percent
unlock_nova_esperanca_parque,nova_esperanca,parque_dos_coqueiros,maturity,upt_occupied_percent,0.25,0,0,natural_growth,0.25
unlock_parque_palmeiras,parque_dos_coqueiros,jardim_das_palmeiras,green_area,praca_arborizada,1,35000,15,urban_improvement,0.25
unlock_palmeiras_vale_verde,jardim_das_palmeiras,vale_verde,green_area,parque_bairro,1,45000,20,urban_improvement,0.25
unlock_rio_lagoa,rio_claro,lagoa_clara,bridge,ponte_rio_claro,1,180000,45,access,0.25
unlock_centro_farol,centro_imperial,alto_do_farol,reputation,institutional_reputation,60,0,0,institutional,0.25
```

## 11.2 `region_adjacency.csv`

```
from_region,to_region,access_type,blocked_by,priority
nova_esperanca,parque_dos_coqueiros,land_growth,initial_maturity,1
parque_dos_coqueiros,jardim_das_palmeiras,green_corridor,green_project_required,2
jardim_das_palmeiras,vale_verde,green_corridor,neighborhood_park_required,3
rio_claro,lagoa_clara,river_access,bridge_required,5
nova_redinha,dunas_do_sol,coastal_access,transit_required,7
```

## 11.3 Campos recomendados por bairro

```
neighborhood_id
name
class
vocation
zone
upt_total
upt_occupied
upt_reserved
unlock_state
unlock_requirements
infrastructure_projects
adjacent_regions
available_lots
blocked_lots
strategic_lots
```

## 11.4 Estados de desbloqueio

```
locked
interest_available
project_available
project_in_progress
unlocked_partial
unlocked_full
```

## 11.5 `region_upt_distribution.csv`

Arquivo vigente da UPT v0.2 para a distribuição assimétrica dos 22 bairros:

```
neighborhood_id,role,upt_total,playable_lots,construction_min,construction_max
nova_esperanca,popular_expansao,380,36,24,30
jardim_das_palmeiras,bairro_inicial,360,32,20,26
centro_imperial,centro_principal,820,60,42,44
porto_azul,porto_logistica,620,45,28,34
```

---

# 12. Processador recomendado

Criar módulo especializado:

```
scripts/map/region_unlock_processor.gd
```

## 12.1 Responsabilidade

O `RegionUnlockProcessor` deve:

- receber bairros, lotes, população, infraestrutura e regras;
- calcular maturidade territorial;
- identificar desbloqueios disponíveis;
- validar requisitos;
- retornar projetos possíveis;
- retornar bairros desbloqueáveis;
- não alterar diretamente o `GameState`;
- não emitir eventos diretamente;
- não acessar UI.

## 12.2 Fluxo arquitetural

```
GameState
→ RegionUnlockProcessor.evaluate_unlocks(...)
→ resultado
→ GameState aplica mudanças no estado global
→ EventBus.emit("region_unlock_available", data)
→ EventBus.emit("region_unlock_project_started", data)
→ EventBus.emit("region_unlocked", data)
→ UI, Gazeta e NotificationManager reagem
```

## 12.3 Eventos sugeridos

```
region_unlock_available
region_unlock_project_started
region_unlock_project_completed
region_unlocked
regional_infrastructure_updated
neighborhood_value_changed
regional_vocation_changed
```

---

# 13. Impacto visual

O mapa deve ser construído bairro por bairro.

Cada bairro deve ter identidade visual própria:

```
Não é apenas "Bairro 2 liberado".
É "construímos a ponte", "urbanizamos a margem", "implantamos saneamento", "criamos terminal", "abrimos estrada costeira".
```

## 13.1 Elementos visuais por bairro

|Tipo de bairro|Elementos visuais|
|---|---|
|Inicial/popular|casas simples, pequenos comércios, ruas locais, praça simples|
|Verde/residencial|árvores, parques, ciclovias, casas médias|
|Turístico/praia|hotéis, pousadas, orla, quiosques, calçadão|
|Fluvial|rio, ponte, margem urbanizada, áreas de lazer|
|Logístico/porto|galpões, porto, vias largas, caminhões, pátios|
|Centro|prédios maiores, órgãos, bancos, praças institucionais|
|Premium|condomínios, mirantes, arborização forte, avenidas limpas|
|Ambiental/futuro|dunas, reservas, baixa ocupação, desbloqueio restrito|

---

# 14. Balanceamento econômico inicial mantido

A Rodada 02 não altera diretamente os valores aprovados da Rodada 01 para o fluxo inicial.

Mantém-se como referência:

```
Caixa inicial: R$ 250.000,00
Lote inicial típico: R$ 50.000,00
Casa Simples:
- custo de construção: R$ 85.000,00
- valor de mercado: R$ 309.375,00
- receita mensal: R$ 1.546,88
- custo mensal: R$ 1.237,50
- renda líquida mensal: R$ 309,38
```

## 14.1 Interpretação atual

A Casa Simples continua sendo um ativo inicial seguro e fraco.

Ela serve para:

- ensinar compra e construção;
- gerar primeira renda positiva;
- aumentar patrimônio;
- habilitar crédito;
- melhorar score patrimonial;
- abrir caminho para negócios melhores.

A progressão principal do MVP não deve depender apenas de aluguel residencial.

O crescimento deve vir da combinação entre:

- leilões;
- compra abaixo do valor de mercado;
- crédito e financiamento;
- negócios comerciais;
- turismo;
- profissionais;
- expansão regional;
- oportunidades da Gazeta;
- disputa com NPCs.

---

# 15. Riscos da nova escala

## 15.1 Risco de mapa grande demais

Com 845 lotes estimados, o mapa pode ficar pesado se tudo for instanciado de forma ingênua.

Mitigação:

- carregar por bairro/chunk;
- usar modelos low-poly;
- usar materiais compartilhados;
- evitar física pesada;
- manter colisão simples por lote;
- não renderizar detalhes de bairros distantes;
- separar lote econômico de detalhe visual.

## 15.2 Risco de progressão lenta

Com mais território, o jogador pode se sentir perdido se a progressão não for guiada.

Mitigação:

- liberar poucos lotes no início;
- usar Dashboard para ação sugerida;
- usar Gazeta para orientar oportunidades;
- usar desbloqueios com objetivos claros;
- usar tutoriais progressivos;
- manter primeiro bairro simples.

## 15.3 Risco de inflação patrimonial

Como o patrimônio usa valor de mercado, o jogador pode parecer rico cedo sem ter caixa.

Mitigação:

- crédito deve analisar caixa, renda e dívida, não só patrimônio;
- ativos ilíquidos não devem equivaler a dinheiro livre;
- venda rápida pode aplicar desconto;
- garantias devem ter haircut;
- leilões forçados devem pagar menos que valor de mercado.

---

# 16. Implementação sugerida — etapa controlada

## 16.1 Módulo

```
Módulo 3 — Mapa, Regiões e UPT
Submódulo 3.6 — Áreas bloqueadas e desbloqueáveis
```

## 16.2 Objetivo

Criar a primeira versão do sistema de desbloqueio por bairro usando requisitos territoriais simples.

## 16.3 Arquivos novos sugeridos

```
scripts/map/region_unlock_processor.gd
data/balance/region_unlock_rules.csv
data/balance/region_adjacency.csv
data/balance/region_upt_distribution.csv
tests/test_balance_data.gd
```

## 16.4 Arquivos possivelmente afetados

```
autoload/game_state.gd
scripts/map/map_generator.gd
scripts/ui/regional_info_panel.gd
scripts/ui/dashboard_panel.gd
docs/modulos/mapa.md
docs/regras/regras_terrenos.md
README_TESTS.md
```

## 16.5 Regras de implementação

```
- Não alterar o sistema inteiro de mapa de uma vez.
- Não refatorar UI global nesta etapa.
- Não mudar fórmulas econômicas sem nova revisão.
- Não alterar save/load sem teste.
- Não hardcodar requisitos de desbloqueio dentro do GameState.
- Usar CSV/JSON para regras de bairro e adjacência.
- Manter GameState como orquestrador.
- RegionUnlockProcessor não deve acessar UI.
- RegionUnlockProcessor não deve emitir EventBus diretamente.
```

## 16.6 Testes esperados

```
- calcular maturidade de bairro;
- detectar bairro bloqueado;
- detectar projeto disponível;
- validar requisito de praça/parque;
- validar requisito de ponte;
- validar requisito de reputação;
- iniciar projeto de desbloqueio;
- concluir projeto após duração;
- liberar bairro parcialmente;
- preservar lotes bloqueados após desbloqueio parcial;
- emitir eventos pelo GameState;
- manter save/load compatível.
```

---

# 17. Resultado da Rodada 02

A nova escala de **11.000 UPT** está aprovada como referência para o mapa completo do IP.

O mapa final deve ser construído bairro por bairro, com desbloqueios baseados em infraestrutura, maturidade urbana, acesso físico, reputação, demanda e projetos de expansão.

A progressão territorial deve se tornar parte central do gameplay: o jogador não apenas compra lotes, mas ajuda a transformar uma cidade, abrindo novas regiões por meio de obras, investimento, organização, reputação e leitura estratégica.

## Decisão final

```
Balanceamento territorial UPT v0.2 aprovado.
Mapa completo: 11.000 UPT.
Bairros: 22.
Lotes estimados: 800–900.
Construções finais estimadas: 540–680.
Implementação deve começar bairro por bairro.
Regra de início vigente: bairro mais barato primeiro.
```

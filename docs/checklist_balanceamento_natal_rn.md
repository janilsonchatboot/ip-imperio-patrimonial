# Checklist de Balanceamento — Natal/RN

Referência para calibrar o MVP do IP — Império Patrimonial com mapa inspirado em Natal/RN, usando 22 bairros fictícios.

Última atualização do estado do projeto: 2026-05-26.

## Status dos passos

- [x] Criar documentação base do projeto.
- [x] Criar módulos oficiais e ordem de implementação.
- [x] Criar CSVs iniciais de balanceamento.
- [x] Criar testes Python para validar CSVs e fórmulas simples.
- [x] Criar testes GUT iniciais para Godot.
- [x] Corrigir persistência JSON para Godot 4.6.3.
- [x] Espelhar CSVs de balanceamento dentro do projeto Godot em `res://data/balance/`.
- [x] Definir 22 bairros fictícios do mapa inspirado em Natal/RN.
- [x] Definir classe imobiliária de cada bairro: S, A, B, C ou D.
- [x] Definir preço base por m2 de cada classe.
- [x] Definir tipos de imóveis residenciais, comerciais e turísticos.
- [x] Criar tabela de imóveis com valor de construção, valor de mercado, aluguel e custo mensal.
- [x] Criar regra de aluguel mensal baseada em percentual do custo de construção ou aquisição.
- [x] Criar fórmula de sazonalidade para hotéis e turismo.
- [x] Criar tabela de ações fictícias com preço, setor, dividend yield médio e risco.
- [x] Criar simulação Python de 60 meses para imóveis.
- [x] Criar simulação Python de 60 meses para ações/dividendos.
- [x] Integrar dados de balanceamento ao `GameState` ou módulo econômico.
- [x] Criar testes GUT para compra, construção, renda, custo e patrimônio.
- [x] Revisar balanceamento após primeira rodada jogável.
- [x] Instalar GUT no projeto Godot (`addons/gut`) e validar suíte por CLI.
- [x] Criar teste GUT de ciclo de 6 meses com NPC patrimonialista.
- [x] Validar NPC entrando em leilão, vencendo, construindo e recebendo renda.

## Validação atual
- GUT: **275 testes, 2163 asserts** (todos passando na suíte completa mais recente).
- Recorte GUT de dados/governança/profissionais/participantes: **120 testes, 1029 asserts**.
- Pytest: **22 testes**.
- JSONs de balanceamento validados por `python3 scripts/tools/csv2json.py --batch --check`.
- Godot headless inicializa sem erro.

## Fontes pesquisadas

Estas fontes servem como referência de mercado, não como números finais obrigatórios do jogo.

### Imóveis e aluguel

- Índice FipeZAP Venda Residencial: referência principal para preço médio de venda por m2 em Natal/RN. Link: https://downloads.fipe.org.br/indices/fipezap/fipezap-202601-residencial-venda.pdf
- Índice FipeZAP Locação Residencial: referência principal para aluguel por m2 e rental yield. Link: https://downloads.fipe.org.br/indices/fipezap/fipezap-202601-residencial-locacao.pdf
- Notícias locais com base no FipeZAP apontam Natal por volta de R$ 6.146/m2 no fechamento de 2025 e R$ 6.248/m2 em levantamento mais recente de 2026.
- Referência de locação: Natal em torno de R$ 39,60/m2 no fechamento de 2025 e R$ 41,17/m2 em janeiro de 2026.
- A Fipe informa que não divulga tabela detalhada oficial por bairro, zona ou distrito; por isso os bairros fictícios devem usar classes e multiplicadores, não cópia direta de bairros reais.
- Apoio local: https://www.jolrn.com.br/2026/01/07/precos-dos-imoveis-sobem-em-natal-acima-da-inflacao-e-da-media-nacional/
- Apoio local: https://www.jolrn.com.br/2026/05/06/levantamento-mostra-valorizacao-dos-imoveis-em-natal-acima-da-media-nacional/

### Ações e dividendos

- B3 IDIV: referência oficial para índice de empresas com maior histórico de dividend yield. Link: https://www.b3.com.br/en_us/market-data-and-indices/indexes/indexes-for-segments-and-sectors/dividend-index-idiv.htm
- Metodologia do IDIV: referência para seleção/ponderação por dividend yield. Link: https://www.b3.com.br/data/files/15/D0/4D/4A/4E5D061099BE5706790D8AA8/MetodologiaIDIV_PT1.pdf
- Investidor10/Status Invest podem servir como consulta operacional para indicadores correntes, mas os números devem ser revisados antes de congelar balanceamento. Link: https://investidor10.com.br/acoes/
- Exemplos atuais de grandes ações brasileiras mostram dividend yields em faixas aproximadas como 6% a 13% ao ano para empresas maduras, bancos, utilities, mineração e petróleo. Para o jogo, usar faixas por setor é mais estável que copiar tickers reais.

## Premissas iniciais

### Venda de imóveis

Usar Natal/RN como âncora:

```text
preço_m2_base_b = R$ 6.250
```

Esse valor arredonda a referência recente de Natal para facilitar balanceamento.

### Aluguel

Regra revisada:

```text
aluguel_caixa = custo_de_construcao_ou_aquisicao * 0,01
aluguel_bruto = aluguel_caixa + utilidades + IPTU
```

Ou seja, 1% do custo de construção ou aquisição por mês como caixa efetivo. Utilidades e IPTU são repassados no preço bruto cobrado do inquilino e depois entram como contas pendentes do proprietário. Valor de mercado continua separado para patrimônio, avaliação e IPTU.

Teto operacional:

```text
residenciais:
utilidades + IPTU <= aluguel_caixa * 0,55

comércios, hotéis, pousadas e negócios até nível 3:
utilidades + IPTU = base_liquida * 0,70
```

Em residenciais, os repasses calculados por tabela são reduzidos proporcionalmente se ultrapassarem o limite. Em comércios, hotéis, pousadas e negócios até nível 3, não há aluguel residencial: utilidades + IPTU formam custo fixo operacional equivalente a 70% da base líquida de 1%, ajustada por demanda/sazonalidade quando aplicável.

Observação: a regra anterior de 0,5% ficou baixa para a progressão atual e foi substituída pela régua de 1%.

### Dividendos

Regra inicial:

```text
dividendo_mensal_medio = valor_investido * dividend_yield_anual / 12
```

Exemplo:

```text
R$ 10.000 investidos em ação com DY anual de 8%
= R$ 800 por ano
= R$ 66,67 por mês em média
```

No jogo, o pagamento pode ser mensal médio para simplificar o MVP, mesmo que na vida real dividendos sejam irregulares.

## Classes imobiliárias

| Classe | Perfil | Multiplicador | Preço m2 inicial |
|---|---|---:|---:|
| S | Praia nobre, turismo forte, alta renda | 1,80 | R$ 11.250 |
| A | Área nobre, central ou turística consolidada | 1,35 | R$ 8.440 |
| B | Média consolidada, boa demanda | 1,00 | R$ 6.250 |
| C | Popular organizada, crescimento moderado | 0,75 | R$ 4.690 |
| D | Periférica, baixa infraestrutura inicial | 0,55 | R$ 3.440 |

## 22 bairros fictícios

Nomes fictícios para evitar reproduzir bairros reais diretamente. A inspiração é Natal/RN: costa turística, zonas centrais, áreas residenciais, expansão urbana e periferia.

| # | Bairro fictício | Inspiração funcional | Classe | Preço m2 inicial | Vocação |
|---:|---|---|---|---:|---|
| 1 | Praia Imperial | orla turística premium | S | R$ 11.250 | turismo/hotelaria |
| 2 | Ponta do Sol | praia urbana valorizada | S | R$ 11.250 | hotéis e restaurantes |
| 3 | Areias Douradas | costa residencial de alto padrão | A | R$ 8.440 | residencial premium |
| 4 | Morro Real | área alta/nobre | A | R$ 8.440 | residencial e escritórios |
| 5 | Jardim das Dunas | residencial planejado | A | R$ 8.440 | moradia de alto padrão |
| 6 | Vila Atlântica | turismo médio | B | R$ 6.250 | pousadas e comércio |
| 7 | Lagoa Serena | bairro familiar consolidado | B | R$ 6.250 | residencial |
| 8 | Nova Tirolina | centro nobre fictício | A | R$ 8.440 | serviços e escritórios |
| 9 | Centro Imperial | centro histórico/comercial | B | R$ 6.250 | comércio e governo |
| 10 | Ribeira Nova | porto/cultura/serviços | C | R$ 4.690 | comércio antigo |
| 11 | Cidade Alta Real | centro administrativo | B | R$ 6.250 | governança e serviços |
| 12 | Capim Verde | residencial/comercial médio | B | R$ 6.250 | moradia e comércio |
| 13 | Lagoa Norte | bairro médio em crescimento | C | R$ 4.690 | residencial popular |
| 14 | Planalto do Reino | expansão urbana | C | R$ 4.690 | moradia e logística |
| 15 | Vale Potiguar | área popular densa | C | R$ 4.690 | comércio popular |
| 16 | Nova Esperança | periferia em expansão | D | R$ 3.440 | residencial inicial |
| 17 | Cidade Oeste | zona de crescimento | D | R$ 3.440 | galpões e moradia |
| 18 | Parque das Torres | verticalização média | B | R$ 6.250 | apartamentos |
| 19 | Alvorada Costeira | transição praia/bairro | A | R$ 8.440 | turismo e moradia |
| 20 | Enseada Clara | praia média | B | R$ 6.250 | pousadas |
| 21 | Distrito Industrial Real | área industrial/logística | C | R$ 4.690 | logística e serviços |
| 22 | Portal do Sertão | entrada da cidade | D | R$ 3.440 | terrenos baratos |

## Tipos iniciais de imóveis

| Imóvel | Área base | Classe indicada | Valor em classe B | Aluguel-caixa 1% | Observação |
|---|---:|---|---:|---:|---|
| Kitnet simples | 30 m2 | C/D | R$ 187.500 | R$ 450,00 | entrada residencial |
| Casa simples | 55 m2 | C/D | R$ 343.750 | R$ 850,00 | primeiro ativo do jogador |
| Casa média | 85 m2 | B/C | R$ 531.250 | R$ 1.550,00 | evolução residencial |
| Apartamento médio | 70 m2 | A/B | R$ 437.500 | R$ 1.800,00 | demanda urbana |
| Apartamento premium | 120 m2 | S/A | R$ 750.000 | R$ 3.800,00 | alto padrão |
| Loja pequena | 45 m2 | B/C | R$ 281.250 | R$ 900,00 | comércio inicial |
| Sala comercial | 35 m2 | A/B | R$ 218.750 | R$ 750,00 | serviços |
| Mercado de bairro | 180 m2 | B/C | R$ 1.125.000 | R$ 4.200,00 | negócio maior |
| Pousada simples | 300 m2 | B/C | R$ 1.875.000 | R$ 8.000,00 base | usar ocupação turística |
| Hotel pequeno | 700 m2 | S/A/B | R$ 4.375.000 | R$ 18.000,00 base | usar sazonalidade |

## Fórmula inicial de valor de imóvel

```text
valor_imovel = area_m2 * preco_m2_classe * multiplicador_tipo
```

Multiplicador por tipo:

| Tipo | Multiplicador |
|---|---:|
| residencial simples | 0,90 |
| residencial padrão | 1,00 |
| residencial premium | 1,25 |
| comércio simples | 1,10 |
| sala/escritório | 1,15 |
| hotel/pousada | 1,35 |
| concessionária/utilidade | especial |

## Fórmula inicial de aluguel

```text
aluguel_base = custo_de_construcao_ou_aquisicao * 0,01
aluguel_final = aluguel_base * fator_demanda * fator_ocupacao
```

Para turismo e hotelaria, `aluguel_base` também usa 1% do custo de construção/aquisição; o que varia é o resultado final após ocupação, sazonalidade, demanda e gestão.

Fatores iniciais:

| Fator | Baixo | Normal | Alto |
|---|---:|---:|---:|
| demanda residencial | 0,85 | 1,00 | 1,15 |
| demanda comercial | 0,80 | 1,00 | 1,25 |
| ocupação turística baixa | 0,25 | 0,35 | 0,45 |
| ocupação turística alta | 0,75 | 0,90 | 1,00 |

## Ações fictícias para o jogo

Usar ações fictícias para evitar dependência legal/narrativa de empresas reais. As empresas abaixo podem espelhar setores da B3.

| Ticker fictício | Empresa | Setor | Preço inicial | DY anual médio | Risco | Observação |
|---|---|---|---:|---:|---|---|
| BIMP3 | Banco Imperial | bancos | R$ 38,00 | 7,0% | médio | banco grande e estável |
| ENIP3 | Energia Imperial | energia | R$ 32,00 | 8,0% | baixo/médio | utilidade defensiva |
| AGUA3 | Águas do Reino | saneamento | R$ 28,00 | 6,5% | baixo | concessão regulada |
| CONE3 | Conecta IP | telecom | R$ 22,00 | 4,5% | médio | crescimento + dividendos |
| PETR3 | Petróleo Real | petróleo | R$ 44,00 | 10,0% | alto | cíclica, paga bem em anos bons |
| MINR3 | Mineradora Potiguar | mineração | R$ 58,00 | 7,0% | alto | depende de commodity |
| SEGU3 | Seguradora Imperial | seguros | R$ 34,00 | 6,0% | baixo/médio | defensiva |
| SHOP3 | Shoppings do Reino | imóveis/shoppings | R$ 18,00 | 5,0% | médio | ligada ao consumo |
| HOTE3 | Hotéis Atlânticos | turismo | R$ 16,00 | 3,0% | alto | sazonalidade forte |
| LOGI3 | Logística Imperial | logística | R$ 24,00 | 4,0% | médio | cresce com cidade |

## Faixas recomendadas de dividend yield

| Perfil da empresa | DY anual para o jogo | Uso |
|---|---:|---|
| crescimento | 0% a 3% | reinveste lucro, paga pouco |
| empresa madura | 4% a 7% | padrão equilibrado |
| boa pagadora | 7% a 10% | renda recorrente |
| cíclica especial | 10% a 16% | alto risco, dividendos variáveis |
| empresa em crise | acima de 16% | evitar como padrão; pode ser armadilha |

## Checklist de implementação técnica

- [x] Criar `data/balance/neighborhoods.csv`.
- [x] Criar `data/balance/property_types.csv`.
- [x] Criar `data/balance/stocks.csv`.
- [x] Criar `data/balance/rent_rules.csv`.
- [x] Espelhar esses CSVs em `02_godot_project/ip---imperio-patrimonial/data/balance/`.
- [x] Atualizar `scripts/tools/csv2json.py` para gerar JSONs desses arquivos.
- [x] Criar teste Python para validar 22 bairros.
- [x] Criar teste Python para validar aluguel 1%.
- [x] Criar teste Python para validar dividendos mensais médios.
- [x] Criar simulação Python de 60 meses com 1 imóvel.
- [x] Criar simulação Python de 60 meses com carteira de ações.
- [x] Carregar imóveis do CSV no Godot.
- [x] Carregar ações fictícias do CSV no Godot.
- [x] Trocar construções hardcoded do `GameState` por dados externos.

## Decisões pendentes

- [x] Confirmar se o mapa terá exatamente 22 bairros no MVP ou se 22 será o mapa completo futuro.
- [x] Confirmar se os bairros fictícios acima serão os nomes oficiais.
- [x] Confirmar se o jogo usará valores em escala real ou escala reduzida para melhorar progressão.
- [x] Confirmar se aluguel residencial fica fixo em 1% ao mês como caixa efetivo ou varia por classe/demanda.
- [x] Confirmar se ações terão pagamentos mensais simplificados ou calendário irregular.
- [x] Confirmar se dividendos entram como renda passiva direta no caixa ou em extrato separado.

Decisões registradas em `docs/revisao_balanceamento_rodada_01.md`.

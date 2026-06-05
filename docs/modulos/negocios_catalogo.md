# Módulo 8 — Negócios e Catálogo de Ativos

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 11.

## Responsabilidade

Organizar ativos residenciais, comerciais, turísticos e estratégicos por custo, valor, renda, maturação, UPT, risco e operação.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Pequenos negócios | `01_pequenos_negocios.md` |
| 2 | Médios negócios | `02_medios_negocios.md` |
| 3 | Grandes negócios | `03_grandes_negocios.md` |
| 4 | Negócios estratégicos | `04_negocios_estrategicos.md` |
| 5 | Catálogo de ativos | `05_catalogo_ativos.md` |
| 6 | Maturação de negócios | `06_maturacao_negocios.md` |
| 7 | Operação e falência | `07_operacao_falencia.md` |

## Implementação atual

- Parcial.
- property_types.csv funciona como catálogo inicial de construções.
- `PropertyCatalogProcessor` carrega `property_types.csv` e calcula os campos derivados do catálogo: custo final, valor de mercado, aluguel-caixa, receita mensal, custo mensal, IPTU, UPT, altura visual e modelo de custo.
- `GameState.get_building_data()` continua sendo a fachada pública usada por UI, mapa e regras de construção.
- Negócios comerciais comuns já recebem fator de receita por demanda regional via `GameState.recalculate_asset_revenues_from_regional_demand()`.
- `property_types.csv` possui porte (`business_size`), nível, exigência de contador, maturidade inicial, prazo de maturação, risco base, lote mínimo, permissão de anexação de lotes, vocação ideal, classe recomendada, capacidades, empregos, consumo de utilidades, profissional exigido, regime operacional, modo de falha e marcação para ativo estratégico/papel futuro.
- Negócios com `maturity_months > 0` crescem mensalmente em maturidade e aplicam `maturity_revenue_factor` sobre a receita.
- Negócios comerciais com `operation_regime` de venda diária (`day_business` e `essential_business`) geram entrada de caixa todo dia via `AssetRevenueProcessor.process_daily_business_revenues()`. A receita mensal equivalente continua existindo para demanda, impostos, relatórios e progressão, mas o fechamento mensal exclui essa receita do pagamento em caixa para não duplicar o dinheiro já recebido no dia a dia.
- Comércios, hotéis, pousadas e negócios até nível 3 usam modelo operacional próprio: não têm aluguel residencial; utilidades + IPTU são custo fixo mensal de 70% da base líquida de 1% do custo de construção/aquisição, identificado por `cost_model = business_utilities_tax_fixed`.
- A referência de lojas/estoque/horário de funcionamento do manual de Monopoly Tycoon deve ser adaptada ao IP como regime operacional, capacidade, demanda atendida, custo variável, risco e maturidade, sem copiar microgestão diária de estoque para todo negócio.
- Ainda não há operação complexa, falência operacional ou exigência ativa de profissionais.

## Pendências principais

- Expandir catálogo em categorias oficiais usando o schema consolidado de `property_types.csv`.
- Expandir o uso real dos campos de regime operacional, capacidade, consumo, profissional exigido e falha operacional.
- Ligar custo variável e demanda atendida a utilidades, população, vocação, concorrência, profissionais e infraestrutura regional.
- Integrar exigência de contador/profissionais com bloqueios reais.
- Expandir a renda variável para serviços, turismo e logística.
- Integrar falência operacional com leilões, reputação e Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

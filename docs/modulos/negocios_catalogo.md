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

- Parcial funcional.
- property_types.csv funciona como catálogo inicial de construções.
- `PropertyCatalogProcessor` carrega `property_types.csv` e calcula os campos derivados do catálogo: custo final, valor de mercado, aluguel-caixa, receita mensal, custo mensal, IPTU, UPT, altura visual e modelo de custo.
- `GameState.get_building_data()` continua sendo a fachada pública usada por UI, mapa e regras de construção.
- Negócios comerciais comuns já recebem fator de receita por demanda regional via `GameState.recalculate_asset_revenues_from_regional_demand()`.
- `property_types.csv` possui porte (`business_size`), nível, exigência de contador, maturidade inicial, prazo de maturação, risco base, lote mínimo, permissão de anexação de lotes, vocação ideal, classe recomendada, capacidades, empregos, consumo de utilidades, profissional exigido, regime operacional, modo de falha e marcação para ativo estratégico/papel futuro.
- Negócios com `maturity_months > 0` crescem mensalmente em maturidade e aplicam `maturity_revenue_factor` sobre a receita.
- Negócios comerciais com `operation_regime` de venda diária (`day_business` e `essential_business`) geram entrada de caixa todo dia via `AssetRevenueProcessor.process_daily_business_revenues()`. A receita mensal equivalente continua existindo para demanda, impostos, relatórios e progressão, mas o fechamento mensal exclui essa receita do pagamento em caixa para não duplicar o dinheiro já recebido no dia a dia.
- Comércios, hotéis, pousadas e negócios até nível 3 usam modelo operacional próprio: não têm aluguel residencial; utilidades + IPTU são custo fixo mensal de 70% da base líquida de 1% do custo de construção/aquisição, identificado por `cost_model = business_utilities_tax_fixed`.
- `BusinessOperationFlowProcessor` roda no fechamento mensal depois do recálculo de receita e antes do financeiro, mantendo o `GameState` como fachada fina; ele chama `BusinessOperationProcessor` para calcular risco operacional por ativo usando risco base, compatibilidade/localização, demanda, maturidade, estado visual e cobertura profissional.
- Ativos em risco gravam `operational_risk_score`, `operational_status`, motivo legível, cobertura profissional e data do último check. Falha operacional muda o ativo/lote para `degradado_abandonado`, zera receita bruta do mês, mantém custo/IPTU como prejuízo e emite `business_operation_failed`.
- Profissionais obrigatórios já têm dois efeitos práticos: ausência gera multa de governança e aumenta risco operacional; cobertura reduz risco e acelera moderadamente a maturidade mensal do empreendimento.
- `VentureReturnsPanel` mostra bruto, custo, líquido, maturidade, demanda, risco operacional, status e cobertura profissional por empreendimento.
- A Gazeta publica notícia quando um empreendimento entra em falha operacional.
- A referência de lojas/estoque/horário de funcionamento do manual de Monopoly Tycoon deve ser adaptada ao IP como regime operacional, capacidade, demanda atendida, custo variável, risco e maturidade, sem copiar microgestão diária de estoque para todo negócio.
- Ainda não há operação complexa por estoque/turno, recuperação manual do negócio, leilão forçado por falência operacional ou saturação/concorrência fina por setor.

## Pendências principais

- Expandir catálogo em categorias oficiais usando o schema consolidado de `property_types.csv`.
- Expandir o uso real dos campos de regime operacional, capacidade, consumo e modo de falha.
- Ligar custo variável e demanda atendida a utilidades, população, vocação, concorrência, profissionais e infraestrutura regional.
- Transformar falha operacional em fluxo de recuperação, venda forçada, reputação e possíveis bloqueios conforme o Módulo 16.
- Expandir a renda variável para serviços, turismo e logística.
- Integrar falência operacional com leilões forçados, reputação e concorrência setorial.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

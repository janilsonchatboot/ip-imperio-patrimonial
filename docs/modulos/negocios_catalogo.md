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
- Negócios comerciais comuns já recebem fator de receita por demanda regional via `GameState.recalculate_asset_revenues_from_regional_demand()`.
- `property_types.csv` possui porte (`business_size`), nível, exigência de contador, maturidade inicial, prazo de maturação e risco base.
- Negócios com `maturity_months > 0` crescem mensalmente em maturidade e aplicam `maturity_revenue_factor` sobre a receita.
- Ainda não há operação complexa, falência operacional ou exigência ativa de profissionais.

## Pendências principais

- Expandir catálogo em categorias oficiais.
- Integrar exigência de contador/profissionais com bloqueios reais.
- Expandir a renda variável para serviços, turismo e logística.
- Integrar falência operacional com leilões, reputação e Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.

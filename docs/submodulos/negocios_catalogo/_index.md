# Submódulos — Módulo 8 — Negócios e Catálogo de Ativos

Este índice organiza a documentação do Módulo 8 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Organizar ativos residenciais, comerciais, turísticos e estratégicos por custo, valor, renda, maturação, UPT, risco e operação.

## Submódulos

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
- `property_types.csv` funciona como catálogo inicial de construções e negócios.
- O catálogo já possui porte, nível, UPT, custo, valor, renda, custo mensal, maturidade, risco, lote mínimo, permissão de anexação de lotes, vocação ideal, classe recomendada, capacidades, empregos, consumo de utilidades, profissional exigido, regime operacional, modo de falha e marcação para ativo estratégico futuro.
- Maturação mensal parcial já existe para negócios com `maturity_months > 0`.
- Operação mensal MVP existe via `BusinessOperationProcessor`: calcula risco por demanda, maturidade, localização, estado visual e profissional; falha operacional degrada o ativo e entra na Gazeta.
- Profissional exigido já impacta governança e risco operacional; cobertura reduz risco e acelera maturação.
- Ainda não há operação complexa por estoque/turno, recuperação manual, leilão forçado ou saturação fina por setor.

## Pendências macro

- Expandir catálogo em categorias oficiais usando o schema consolidado.
- Fazer operação mensal consumir melhor capacidade, empregos, utilidades, regime e modos de falha específicos.
- Integrar falência operacional com recuperação, leilões forçados, reputação e crédito.

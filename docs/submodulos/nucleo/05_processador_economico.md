# Submódulo 1.5 — Processador de Renda, Custos, Impostos e Obrigações

## Responsabilidade

Processar os efeitos econômicos periódicos do jogo.

## Implementação atual

Arquivo principal:

- `02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd`

Regra ativa:

- renda mensal positiva é somada ao caixa.

## Regra oficial

O processador econômico deve calcular efeitos periódicos, mas não deve concentrar regras detalhadas de todos os módulos. Ele deve coordenar receitas, custos e obrigações usando dados e interfaces dos módulos responsáveis.

No MVP, o fechamento mensal deve evoluir para:

- renda de ativos;
- custos fixos;
- utilidades;
- profissionais;
- impostos simples;
- dívidas;
- multas;
- manutenção;
- atualização de patrimônio e renda líquida.

## Integrações

- Chamado por `GameState.advance_day()` no fechamento mensal.
- Usa `player_monthly_income`.
- Retorna novo caixa e renda recebida no mês.

## Pendências

- Processar custos mensais.
- Processar impostos.
- Processar dívidas e juros.
- Processar multas.
- Processar manutenção de ativos.
- Gerar extrato econômico mensal.
- Separar cálculo bruto, líquido e lançamento no extrato.

## Critério de conclusão

O submódulo estará completo quando processar receitas, custos, impostos, dívidas, multas, manutenção e obrigações com resultado auditável.

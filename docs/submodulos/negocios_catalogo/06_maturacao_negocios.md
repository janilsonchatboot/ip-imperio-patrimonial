# Submódulo 8.6 — Maturação de negócios

Módulo pai: 8 — Negócios e Catálogo de Ativos
Referência: Documento mestre seção 11.

## Objetivo

Tempo até operação plena e curva de receita.

## Estado atual

- Parcial.
- Parcialmente implementado para negócios com `maturity_months > 0`.
- Ativos construídos recebem `business_maturity`, `maturity_months` e `maturity_revenue_factor`.
- A receita comercial usa demanda regional multiplicada por fator de maturidade.
- O recalculo mensal avança a maturidade até 100.
- Profissional obrigatório coberto acelera moderadamente a maturidade mensal no check operacional.
- Maturidade baixa aumenta risco operacional, especialmente quando combinada com demanda fraca ou profissional ausente.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar curva por porte e tipo de negócio.
- Fazer gestão/profissionais avançados estabilizarem maturação e recuperação.
- Integrar maturação com reputação regional, recuperação e leilões forçados.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

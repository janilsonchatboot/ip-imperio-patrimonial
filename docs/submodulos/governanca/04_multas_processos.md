# Submódulo 15.4 — Multas e processos

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Sanções financeiras e casos legais.

## Estado atual

- Parcial funcional.
- Multas por contas atrasadas são calculadas mensalmente com taxa configurada em `governance_rules.csv`, respeitando a carência `late_bill_days_grace` e teto de 2% do valor da dívida.
- A conta original recebe a marca `governance_fine_applied` quando a multa por atraso é lançada, evitando multa repetida sobre a mesma pendência.
- Ausência de profissional obrigatório gera multa base mais valor por profissional faltante, limitada a 10% do valor do imóvel/ativo afetado.
- Exigência de profissional vem do ativo construído (`requires_accountant`/`requires_manager`) e não do nível do jogador sozinho; imóveis residenciais simples nível 1 não puxam multa de contador.
- Multas de governança são lançadas como `pending_bills` do tipo `governance_fine`; não existe desconto automático direto no caixa.
- Jogador e NPCs devem decidir quando pagar multas e contas, permitindo crise de caixa, priorização de danos, juros e regularização gradual.
- Quando todas as pendências são pagas e não há profissional obrigatório faltando, `GovernanceProcessor.try_regularize_participant()` reverte `notificado`/`restrito` para `regular` e remove restrições derivadas do estado legal.
- A regularização comum não restaura reputação perdida e não limpa estados graves (`bloqueado`/`falido`), que ficam para acordos/processos futuros.
- Processos formais ainda não existem; a consequência atual é financeira, reputacional e de escalada de estado legal.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar processo formal, defesa, acordo, execução e recurso.
- Persistir histórico detalhado de multas/processos por participante.
- Calibrar frequência e severidade das multas por ausência de profissional obrigatório para evitar punição mensal excessiva no começo do jogo.
- Integrar processos com leilões forçados, Gazeta e UI dedicada.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

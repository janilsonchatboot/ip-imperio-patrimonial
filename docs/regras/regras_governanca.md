# Regras — Governança, Reputação e Penalidades

Módulos relacionados: 15, 16, 18, 19, 20 e 21.

## Governança física

O Sistema de Governança Patrimonial deve existir fisicamente no mapa.

Possíveis órgãos:

- Agência Tributária Imperial;
- Junta de Regularização Patrimonial;
- Tribunal Patrimonial;
- Agência de Concessões;
- Departamento de Fiscalização Empresarial;
- Cartório/Registro de Imóveis;
- Câmara de Títulos e Mérito Social;
- Centro de Mediação e Acordos;
- Unidade de Execução e Leilões Forçados.

## Distribuição territorial dos órgãos

Os órgãos não devem ficar todos agrupados em um único bairro.

Regra visual:

- bairro inicial: posto local do Governo Imperial;
- bairros comuns: Unidade Distrital do Império;
- bairros centrais, nobres ou estratégicos: órgãos principais distribuídos por função;
- a distribuição deve acompanhar o desbloqueio gradual do mapa e a maturidade territorial.

O guia de implementação da malha institucional foi concluído e arquivado em `01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`.

## Relação com o Império

O Império vira rival quando o jogador ignora regras, atrasa obrigações, burla sistema, frauda, manipula, acumula irregularidades ou cresce sem organização.

O Império vira aliado quando o jogador paga obrigações, organiza empresas, contrata profissionais, investe socialmente, conquista títulos e mantém transparência.

Reputação alta melhora oportunidades, acordos e tratamento, mas não anula crimes graves.

## Penalidades

- Multas de governança devem ser lançadas como obrigação pendente (`pending_bills`) e não como desconto automático de caixa.
- Conta atrasada só gera multa depois da carência configurada em `governance_rules.csv` (`late_bill_days_grace`), com teto de 2% do valor da dívida.
- A multa por atraso é aplicada uma vez por conta de origem; a conta recebe marca de controle para evitar cobrança repetida da mesma penalidade.
- Falta de profissional obrigatório também gera `pending_bills` de governança, preservando a decisão do jogador/NPC entre pagar tudo, pagar parte ou acumular risco.
- Multa por falta de profissional obrigatório deve respeitar teto de 10% do valor do imóvel/ativo afetado.
- A exigência de profissional vem do ativo construído, não do nível do jogador sozinho; imóvel residencial simples nível 1 não deve gerar multa de contador ou gerente.
- Quitar todas as contas/multas pendentes e atender profissionais obrigatórios regulariza automaticamente estados comuns `notificado` e `restrito`, removendo as restrições derivadas desses estados.
- A regularização financeira zera o contador de infrações de governança, mas não restaura reputação perdida automaticamente.
- Estados graves como `bloqueado` e `falido` não são limpos por pagamento simples; devem exigir acordo, processo ou outro fluxo institucional dedicado.
- Três notificações graves ignoradas podem gerar prisão de 3 anos no tempo do jogo.
- Reincidência pode gerar prisão de 5 anos.
- Prisão limita ações do jogador, mas não paralisa totalmente o jogo.

Durante prisão, o jogador pode:

- contratar profissionais;
- pagar dívidas;
- pagar impostos;
- pagar multas;
- regularizar obrigações;
- manter operações por profissionais.

## Falência durante prisão

| Situação | Risco |
|---|---:|
| Primeira prisão, sem gerente | 10% dos negócios após 2 anos |
| Primeira prisão, com gerente | 5% |
| Reincidência, sem gerente | 30% |
| Reincidência, com gerente | 10% |

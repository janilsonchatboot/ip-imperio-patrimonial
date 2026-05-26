# Módulo: NPCs, Personalidades e Estratégias

Responsabilidades:

- Controlar competidores, personalidades, decisões, evolução, falência, substituição, rivalidades, parcerias e falas públicas.
- Aplicar eficiência por perfil sem quebrar a regra de igualdade entre jogador e NPCs.
- Integrar NPCs com leilões, mercado, investimentos, reputação, Gazeta, governança e penalidades.

## Separação entre módulo 2 e módulo 14

O módulo 2 mantém dados comuns de participante:

- caixa;
- renda;
- patrimônio;
- nível;
- reputação;
- ativos;
- dívidas;
- estado legal.

O módulo 14 mantém comportamento específico de NPC:

- personalidade;
- estratégia;
- eficiência por perfil;
- rivalidade;
- parceria;
- falas públicas;
- falência e substituição.

## Submódulos de personalidades

| # | Personalidade | Documentação |
|---:|---|---|
| 1 | Imobiliário / Patrimonialista | [Abrir](../submodulos/npcs/personalidades/01_imobiliario_patrimonialista.md) |
| 2 | Investidor | [Abrir](../submodulos/npcs/personalidades/02_investidor.md) |
| 3 | Filantropo | [Abrir](../submodulos/npcs/personalidades/03_filantropo.md) |
| 4 | Empresarial | [Abrir](../submodulos/npcs/personalidades/04_empresarial.md) |
| 5 | Institucional | [Abrir](../submodulos/npcs/personalidades/05_institucional.md) |
| 6 | Agressivo em leilões | [Abrir](../submodulos/npcs/personalidades/06_agressivo_leiloes.md) |
| 7 | Conservador | [Abrir](../submodulos/npcs/personalidades/07_conservador.md) |
| 8 | Especulador | [Abrir](../submodulos/npcs/personalidades/08_especulador.md) |
| 9 | Gestor organizado | [Abrir](../submodulos/npcs/personalidades/09_gestor_organizado.md) |
| 10 | Problemático/legalmente arriscado | [Abrir](../submodulos/npcs/personalidades/10_problematico_legal.md) |
| 11 | Turístico/hoteleiro | [Abrir](../submodulos/npcs/personalidades/11_turistico_hoteleiro.md) |
| 12 | Concessionário / Infraestrutura Essencial | [Abrir](../submodulos/npcs/personalidades/12_concessionario_infraestrutura.md) |

## Regras comuns dos NPCs

- NPCs e jogador seguem as mesmas regras-base: caixa disponível, patrimônio, limite de leilões, limite de papéis, impostos, reputação, profissionais, penalidades, falência e risco institucional.
- A diferença dos NPCs é a eficiência programada por perfil.
- Todos os NPCs devem ser competitivos em várias áreas, mas com força maior no próprio perfil.
- NPC que quebrar financeiramente sai do jogo.
- Depois da saída, outro NPC entra com novo nome e personalidade aleatória.
- O novo NPC não precisa ter o mesmo perfil do anterior.
- Ao clicar em ativo de NPC, o jogador deve poder ver nome, perfil principal, características, relação com o jogador, reputação e talvez títulos.
- Relações não são fixas: rival pode virar parceiro.
- Parcerias podem surgir por participação nos mesmos negócios, ações/cotas, doações, cooperação indireta ou envolvimento conjunto em múltiplos negócios.

## Eficiência por Personalidade e Nível

Cada NPC possui uma personalidade principal que define suas prioridades estratégicas e seus graus de eficiência por área do jogo.

Essa eficiência não representa lucro automático. Ela altera a qualidade das decisões do NPC: escolha de ativos, timing de compra, agressividade em leilões, controle de risco, cumprimento de obrigações, resposta a eventos e capacidade de identificar oportunidades.

Fonte estruturada:

- `data/npcs/personality_efficiencies.json`
- `02_godot_project/ip---imperio-patrimonial/data/npcs/personality_efficiencies.json`

### Áreas avaliadas

| Sigla | Área | Afeta |
|---|---|---|
| IMO | Imóveis / Patrimônio | Compra, venda, aluguel, valorização, terrenos |
| INV | Investimentos | Papéis, ações, dividendos, empresas listadas |
| NEG | Negócios | Comércio, empresas, expansão, operação |
| LEI | Leilões | Lances, disputas privadas, timing de compra |
| GOV | Governança | Impostos, multas, reputação institucional, concessões |
| SOC | Social / Títulos | Filantropia, reputação social, instituições |
| TUR | Turismo / Hotelaria | Hotéis, sazonalidade, regiões turísticas |
| INF | Infraestrutura / Concessões | Água, energia, saneamento, telecom, transporte |

### Graus de eficiência

| Grau | Nome | Efeito prático |
|---|---|---|
| S | Especialista | Decide muito bem naquela área; identifica oportunidades cedo. |
| A | Forte | Atua bem e costuma evitar erros importantes. |
| B | Competente | Atua normalmente, sem vantagem especial. |
| C | Fraco | Age tarde, erra análise ou evita aquele tipo de operação. |
| D | Muito fraco | Alta chance de má decisão, negligência ou baixa prioridade. |

### Tabela inicial das 12 personalidades

| # | Personalidade | IMO | INV | NEG | LEI | GOV | SOC | TUR | INF |
|---:|---|---|---|---|---|---|---|---|---|
| 1 | Imobiliário / Patrimonialista | S | B | B | A | B | C | C | C |
| 2 | Investidor | B | S | B | C | B | C | C | B |
| 3 | Filantropo | C | B | C | C | A | S | C | C |
| 4 | Empresarial | B | B | S | B | B | C | C | C |
| 5 | Institucional | B | B | B | B | S | A | C | A |
| 6 | Agressivo em Leilões | A | C | B | S | C | D | C | C |
| 7 | Conservador | B | B | B | C | A | B | C | C |
| 8 | Especulador | A | A | C | A | C | D | C | C |
| 9 | Gestor Organizado | B | B | A | B | A | B | B | B |
| 10 | Problemático / Arriscado | B | C | A | A | D | D | C | D |
| 11 | Turístico-Hoteleiro | B | B | A | B | B | C | S | C |
| 12 | Concessionário / Infraestrutura | B | A | B | A | A | C | B | S |

### Evolução por nível

| Nível | Modificador de eficiência | Comportamento |
|---|---|---|
| Aprendiz / Microempresário | -1 grau temporário em áreas secundárias | Ainda erra bastante e tem pouca estrutura. |
| Bronze / Pequeno Empresário | Grau normal da personalidade | Atua conforme o perfil base. |
| Prata / Empresário Nível 2 | +1 grau em área principal ou secundária forte | Fica mais competitivo. |
| Ouro / Gestor Organizado | +1 grau na área principal e +1 em uma secundária | Vira rival avançado e consistente. |

Nenhum NPC pode passar de grau S. Se um bônus elevar uma área acima de S, o excesso vira melhoria de consistência, reduzindo erros, atrasos e decisões ruins naquela área.

Fórmula inicial:

```text
eficiencia_final = grau_base_personalidade
                 + bonus_nivel
                 + bonus_profissionais
                 - penalidade_reputacao
                 - penalidade_caixa/risco
```

### Exemplo de implementação

```json
{
  "id": "npc_antonio_valenca",
  "nome": "Antônio Valença",
  "personalidade": "Concessionário / Infraestrutura",
  "nivel": "Prata",
  "eficiencias": {
    "imoveis": "B",
    "investimentos": "A",
    "negocios": "B",
    "leiloes": "A",
    "governanca": "A",
    "social": "C",
    "turismo": "B",
    "infraestrutura": "S"
  },
  "preferencias": {
    "prioriza_concessoes": true,
    "prioriza_reputacao_limpa": true,
    "aceita_divida_alta": true,
    "risco_legal": "baixo"
  }
}
```

## Personalidade não trava estratégia

A personalidade define preferência e eficiência, mas não impede o NPC de atuar em outras áreas.

- Um NPC Investidor ainda pode comprar imóveis.
- Um NPC Filantropo ainda pode participar de leilões.
- Um NPC Empresarial ainda pode investir em papéis.
- Um NPC Conservador ainda pode disputar concessões.

A diferença é que eles terão prioridades, riscos e qualidade de decisão diferentes.

## Rivalidade, Parcerias e Relações com NPCs

Cada NPC possui uma relação dinâmica com o jogador e com outros NPCs.

Essa relação pode variar entre rivalidade forte, rivalidade moderada, neutralidade, parceria comercial e parceria estratégica.

A rivalidade não deve ser apenas narrativa. Ela deve afetar decisões práticas dos NPCs, como:

- disputar leilões contra o jogador;
- cobrir propostas em ativos privados;
- comprar papéis de empresas estratégicas;
- tentar bloquear oportunidades;
- fazer provocações públicas;
- reagir a conquistas do jogador;
- evitar ou buscar parcerias;
- apoiar ou não instituições sociais do jogador;
- comentar eventos na Gazeta Patrimonial.

As relações não são fixas. Um rival pode virar parceiro se houver cooperação comercial, participação em negócios em comum, doações para instituições sociais, respeito indireto ou interesses alinhados.

Da mesma forma, um parceiro pode virar rival se houver disputa direta, sabotagem econômica, compra agressiva de ativos, concorrência em títulos, quebra de confiança ou conflitos em leilões.

Fonte estruturada:

- `data/npcs/relationship_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/npcs/relationship_rules.json`

### Escala de relação entre jogador e NPC

| Pontuação | Estado da relação | Comportamento |
|---:|---|---|
| -100 a -70 | Rival declarado | Ataca em leilões, provoca na Gazeta, tenta bloquear oportunidades. |
| -69 a -30 | Rival competitivo | Disputa bastante, cobre ofertas, evita parceria. |
| -29 a +29 | Neutro | Age por interesse próprio, sem foco especial no jogador. |
| +30 a +69 | Parceiro comercial/social | Pode cooperar, investir junto, doar ou evitar ataques diretos. |
| +70 a +100 | Aliado estratégico | Pode apoiar projetos, defender publicamente e priorizar cooperação. |

### Eventos que aumentam rivalidade

| Evento | Efeito sugerido |
|---|---|
| Jogador vence leilão importante contra NPC | -10 a -25 |
| Jogador cobre proposta privada do NPC | -10 |
| Jogador compra ativo estratégico que o NPC queria | -15 |
| Jogador compra controle de empresa onde NPC tinha interesse | -20 |
| Jogador prejudica dividendos de empresa compartilhada | -20 a -40 |
| Jogador provoca ou ultrapassa NPC em título/reputação | -5 a -15 |
| Jogador domina região principal do perfil do NPC | -10 a -30 |
| Jogador faz oferta agressiva em ativo do NPC | -10 |
| Jogador causa perda indireta ao NPC | -15 a -40 |

### Eventos que reduzem rivalidade e criam parceria

| Evento | Efeito sugerido |
|---|---|
| Jogador e NPC participam do mesmo negócio | +10 |
| Jogador investe em empresa do NPC | +10 a +20 |
| NPC investe em empresa do jogador | +10 a +20 |
| Jogador doa para instituição social do NPC | +10 |
| NPC doa para instituição social do jogador | +10 |
| Ambos compartilham 3 negócios ou mais | +25 |
| Jogador evita disputar ativo estratégico do NPC | +5 |
| Jogador ajuda indiretamente região onde NPC atua | +10 |
| Parceria filantrópica relevante | +15 a +30 |

### Rivalidade por personalidade

| Personalidade | Como rivaliza |
|---|---|
| Imobiliário / Patrimonialista | Disputa terrenos, imóveis premium e regiões de valorização. |
| Investidor | Compra papéis estratégicos, disputa controle societário e dividendos. |
| Filantropo | Compete por títulos sociais, prestígio e projetos comunitários. |
| Empresarial | Abre negócios concorrentes e disputa mercados regionais. |
| Institucional | Compete por concessões, reputação limpa e oportunidades do Império. |
| Agressivo em Leilões | Rivaliza diretamente, cobre lances e provoca publicamente. |
| Conservador | Evita conflito direto, mas pode se afastar se o jogador for arriscado. |
| Especulador | Tenta comprar antes, revender caro e capturar ativos em crise. |
| Gestor Organizado | Rivaliza por eficiência, estabilidade e reputação empresarial. |
| Problemático / Arriscado | Pode criar conflitos, escândalos, provocações e disputas imprevisíveis. |
| Turístico-Hoteleiro | Disputa praias, hotéis, restaurantes turísticos e eventos. |
| Concessionário / Infraestrutura | Disputa concessões, serviços essenciais e ativos estratégicos raros. |

### Rivalidade narrativa na Gazeta Patrimonial

A Gazeta deve transformar rivalidade em narrativa pública.

Situações que geram fala pública:

- NPC vence leilão contra o jogador;
- jogador vence leilão contra NPC;
- NPC conquista título antes do jogador;
- jogador ultrapassa NPC em patrimônio;
- NPC perde empresa ou vai à falência;
- jogador compra ativo desejado por NPC;
- NPC e jogador disputam uma mesma região;
- NPC e jogador viram parceiros comerciais;
- NPC problemático sofre investigação;
- NPC agressivo provoca depois de vitória.

Exemplos de falas:

- "Mais sorte da próxima vez, Janilson."
- "Esse leilão mostrou quem realmente entende de patrimônio."
- "Ele acha que será dono da cidade, mas ainda falta muito chão."
- "Rivalidade faz parte dos negócios. Hoje vencemos uma disputa importante."
- "Apesar das disputas, reconheço que essa parceria pode fortalecer a cidade."

### Rivalidade não pode virar trapaça

A rivalidade altera prioridade, agressividade e comportamento do NPC, mas não permite que ele ignore regras do jogo.

Mesmo um rival declarado ainda precisa respeitar:

- caixa disponível;
- limite de leilões;
- limite de papéis;
- reputação;
- exigências de concessão;
- impostos;
- risco de dívida;
- profissionais;
- penalidades;
- possibilidade de falência.

### Integração com eficiência

A tabela de eficiência define em que o NPC é bom. A tabela de rivalidade define contra quem ele usa essa força.

| NPC | Eficiência alta | Rivalidade alta contra jogador gera |
|---|---|---|
| Patrimonialista | Imóveis + leilões | Disputa terrenos e imóveis que o jogador quer |
| Investidor | Papéis | Compra participação em empresas estratégicas |
| Filantropo | Social/títulos | Compete por prestígio e manchetes positivas |
| Agressivo | Leilões | Cobre lances só para pressionar |
| Concessionário | Infraestrutura | Disputa concessões raras e caras |
| Turístico | Turismo | Compra terrenos de praia e hotéis antes da alta |

## Balanceamento pendente

Cada personalidade ainda precisa de calibração numérica:

- agressividade em leilão;
- tolerância a dívida;
- preferência por imóveis;
- preferência por papéis;
- peso de reputação;
- risco jurídico;
- chance de parceria;
- estilo de fala pública.

## Status atual

- Documentação inicial criada.
- `GameState.npcs` cria 12 NPCs iniciais com `personality_id`.
- O primeiro NPC de ciclo MVP é Antônio Valença (`npc_001`), perfil `imobiliario_patrimonialista`, usado como molde funcional.
- `GameState.process_npc_simple_actions()` executa uma decisão simples por ciclo: construir em lote privado vazio ou escolher lote público disponível, abrir leilão público imperial e dar lance respeitando caixa, limite operacional e teto de lance.
- A pontuação inicial considera classe do lote, demanda regional, vocação e aderência entre personalidade e categoria da construção.
- O NPC ainda usa uma rotina de MVP, não uma IA completa. Rivalidade, parceria, falas públicas, crédito, falência, venda de ativos, leilões privados, concessões e reputação dinâmica continuam pendentes.
- O módulo 2 possui a entidade-base `Participant.create_npc()` e a persistência do estado econômico; este módulo define como a personalidade usa esse estado para decidir.

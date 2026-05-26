# Regras Gerais Consolidadas — IP: Império Patrimonial

Fonte principal: `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`  
Fontes de apoio: `01_documentacao/CONTEXTO_PARA_IA.md`, `01_documentacao/PLANEJAMENTO_IP.md`, `11_modulos/MODULOS_OFICIAIS_IP.md`

Este documento consolida as regras centrais do projeto para orientar implementação, balanceamento e revisão. Ele não substitui o Documento Mestre. Em caso de conflito, prevalece a ordem oficial:

1. `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`
2. `11_modulos/MODULOS_OFICIAIS_IP.md`
3. `01_documentacao/PLANEJAMENTO_IP.md`
4. código atual validado

## Estado de implementação validado em 2026-05-26

O MVP já possui base funcional para núcleo, calendário, ciclos mensais/anuais simples, participantes, mapa em lotes, UPT, compra direta temporária, leilão público imperial, construção básica, estados visuais iniciais, população/demanda regional, renda comercial por demanda, catálogo inicial de ativos, Gazeta simples e NPC patrimonialista de ciclo.

O primeiro ciclo de NPC validado permite ao NPC escolher lote, abrir leilão público, dar lance, vencer, receber o terreno, construir, concluir a obra e receber renda mensal em simulação de seis meses.

Validação atual:

- GUT no Godot: 48 testes, 290 asserts.
- Pytest Python: 20 testes.
- Inicialização Godot headless sem erro.

## Regra-mãe

Patrimônio cresce melhor quando dinheiro, gestão, reputação, responsabilidade social, mercado, instituições, território e NPCs estão conectados.

O jogo deve ser uma simulação patrimonial, empresarial, urbana e institucional com realismo jogável. O jogador começa pequeno e cresce por patrimônio, renda, reputação, negócios, investimentos e influência.

## Regras estruturantes

- O jogo deve ser modular.
- A taxonomia vigente tem 24 módulos oficiais.
- A prioridade inicial é single-player com NPCs.
- Jogador e NPCs seguem as mesmas regras-base.
- NPCs não recebem dinheiro mágico nem ignoram limites.
- A cidade deve crescer, mudar de vocação, valorizar, degradar e reagir às ações dos participantes.
- A complexidade deve ser progressiva.
- Reputação, títulos e profissionais precisam ter efeito prático.
- Não existe impunidade automática: reputação ajuda, mas infrações graves continuam tendo consequências.
- O jogo deve permitir estilos imobiliário, investidor, filantropo, empresarial, institucional e platinador.

## Regras não negociáveis

- O termo oficial é `UPT`.
- Terrenos públicos começam pertencendo ao Império.
- Terrenos públicos entram somente por leilão público imperial.
- Ativos privados podem ser negociados diretamente ou por disputa privada.
- Leilões comuns não exigem reputação limpa.
- Leilões institucionais e concessões exigem reputação limpa.
- Concessões de serviços essenciais são raras, caras e temporárias.
- Todo prédio, negócio e casa paga utilidades.
- Profissionais são obrigatórios conforme a complexidade.
- Contador não é obrigatório para negócios pequenos nível 1.
- A partir de negócios nível 2, contador passa a ser obrigatório.
- Prisão limita ações do jogador, mas não paralisa totalmente o jogo.
- Sem profissionais, empresas podem falir durante prisão ou restrição.
- Títulos sociais têm efeitos práticos.
- Reputação melhora ou piora a relação com o Império.
- Crescer patrimônio sem organização aumenta fiscalização.
- Papéis e ações refletem o desempenho real das empresas.
- Má gestão proposital para manipular papéis gera risco institucional.
- Hotéis dependem fortemente de localização turística.
- Turismo tem sazonalidade anual.
- A cidade pode mudar de vocação positiva ou negativamente.
- O jogo deve ter múltiplos finais equilibrados.

## Regras por área

### Núcleo do jogo

O núcleo controla calendário, ciclos mensais e ciclos anuais. Renda, despesas, impostos, dívidas, multas, manutenção e obrigações devem ser processados em ciclos regulares.

O núcleo deve emitir eventos para outros módulos, como imposto vencendo, abertura de leilão, fiscalização, aumento populacional, queda de ocupação, notícia da Gazeta e mudanças econômicas.

O núcleo deve coordenar, não concentrar todas as regras de negócio. Regras detalhadas de turismo, NPCs, crédito, reputação, concessões, papéis e títulos pertencem aos módulos próprios e devem ser acionadas por eventos ou interfaces bem definidas.

### Participantes, jogador e progressão

Jogador e NPCs são participantes. Cada participante possui caixa, patrimônio, renda, nível, reputação, ativos, dívidas, papéis, títulos, profissionais e estado legal.

Níveis por renda líquida mensal:

| Renda mensal | Nível |
|---:|---|
| R$ 10.000 | Aprendiz / Microempresário Autônomo |
| R$ 100.000 | Bronze / Pequeno Empresário |
| R$ 500.000 | Prata / Empresário Nível 2 |
| R$ 1.000.000 | Ouro / Empresário Nível 3 / Gestor Organizado |

Também deve existir progressão por patrimônio líquido. Patrimônio afeta acesso a negócios maiores, crédito, visibilidade institucional, pressão fiscal, profissionais melhores, eventos, títulos e reputação entre NPCs.

Limites de leilão:

| Nível | Compra | Venda |
|---|---:|---:|
| Aprendiz / Microempresário | 1 | 1 |
| Bronze / Pequeno Empresário | 2 | 2 |
| Prata ou superior | 3 | 3 |
| Profissional especializado nível extra 1 | 4 | 4 |
| Profissional especializado nível extra 2 | 5 | 5 |

Limites de papéis:

| Estágio | Limite |
|---|---:|
| Inicial | até 100 ações variadas |
| Intermediário | até 500 ações variadas |
| Avançado | até 1.000 ações variadas |
| Profissional nível 1 | até 5.000 ações |
| Profissional nível 2 | até 10.000 ações |

### Mapa, regiões e UPT

`UPT` significa Unidade de Parcela Territorial. É a métrica abstrata para balancear ocupação territorial.

Referências de escala:

| Métrica | Referência |
|---|---:|
| Capacidade residencial/econômica | 5.000 UPT |
| Governo, instituições, infraestrutura e outros ativos | 1.000 UPT |
| Capacidade total de referência | 6.000 UPT |
| População final aproximada | 1.000.000 habitantes |
| Capacidade hoteleira máxima | 60.000 acomodações/quartos |
| Rotatividade turística anual | 2.000.000 turistas |

O mapa é inspirado em Natal/RN, mas usa nomes fictícios. Deve conter praias, bairros, áreas turísticas, rios, pontes, áreas comerciais, polos logísticos, aeroporto, porto, ferrovias e área institucional.

### Desbloqueio de áreas

Áreas bloqueadas não liberam terrenos para leilão. Ao desbloquear uma área, o Império não anuncia todos os terrenos: inicialmente anuncia poucos, idealmente 3, começando pelos piores ou menos estratégicos.

Terrenos melhores ficam disponíveis quando jogador ou NPC manifesta interesse. Participantes com reputação ou títulos altos podem receber avisos diferenciados.

### Terrenos, imóveis e construções

Todos os terrenos iniciais pertencem originalmente ao Império. Depois de comprados, tornam-se propriedade privada.

Cada construção deve ter tipo, nível, custo, tempo de construção, UPT ocupada, capacidade, consumo de utilidades, manutenção, receita potencial, dependência de população/turismo/logística/infraestrutura, impacto regional e estado visual.

O Módulo 4 controla o estado operacional e econômico dos ativos físicos. O Módulo 5 representa visualmente esses estados no mapa.

Construções residenciais atraem população; população cria demanda; demanda sustenta comércio e serviços; infraestrutura melhora a região; regiões amadurecidas permitem negócios maiores.

Estados visuais obrigatórios:

- terreno vazio;
- obra em andamento;
- construção concluída/ativa;
- construção reformada/ampliada/premium;
- abandonado/fechado/degradado;
- em leilão/interditado/recuperação.

Esses estados devem afetar mapa, renda, manutenção, leilão, decadência regional, notificações, governança e Gazeta.

Observação de MVP: o protótipo atual ainda permite compra direta de lote pelo painel. Isso é simplificação temporária; a regra final para terreno público deve passar por leilão público.

### População, demanda e crescimento urbano

Habitação atrai população. População cria demanda por comércio e serviços. Comércio e serviços geram renda, empregos e fluxo. Infraestrutura melhora a região.

Negócios em área sem população não devem gerar boa renda, exceto negócios logísticos, turísticos, digitais ou conectados a demanda externa.

Regiões podem evoluir para residencial, mista, comercial, turística, empresarial, polo logístico ou polo premium. Também podem degradar por falência, abandono, vacância, queda de fluxo, piora de serviços, queda do turismo, fuga de investimentos ou problemas institucionais.

### Vocação regional e localização

Cada região ou terreno pode ter classificação de localização por tipo de empreendimento. As classes são `S`, `A`, `B`, `C` e `D`. A mesma região pode ser `S` para hotel e `C` para hipermercado.

A análise considera população, renda, fluxo, turismo, praia, infraestrutura, transporte, concorrência, logística, vocação, serviços essenciais e potencial futuro. Profissionais especializados podem revelar análise de localização ao jogador.

### Negócios e catálogo de ativos

Negócios pequenos são simples no início. Negócios médios e grandes exigem mais profissionais, custos, obrigações e risco.

Negócios não começam na rentabilidade máxima. A rentabilidade amadurece com população, demanda, infraestrutura, gestão e vocação regional.

Só negócios grandes, estratégicos ou nível 5 devem ter papéis/ações. JDTech e JDCredVIP funcionam como negócios comuns do catálogo, sem privilégio sistêmico.

### Turismo e hotelaria

Turismo não tem receita linear. Hotéis dependem fortemente de localização turística, sazonalidade e eventos.

Referência: média de 4 pessoas por quarto/apartamento. Hotel 4 estrelas de referência tem cerca de 240 quartos e capacidade aproximada de 960 hóspedes.

Ocupação turística sugerida:

| Período | Ocupação aproximada |
|---|---:|
| Alta estação/verão/fim de ano | 90% a 100% |
| Pós-verão | 50% |
| Baixa estação | 20% a 25% |
| Meio do ano/férias/feriados | 40% a 50% |
| Retorno à baixa | 20% a 25% |
| Subida para fim do ano | até 90% a 100% |

Ocupação constante de 100% indica demanda reprimida. Baixa ocupação por vários ciclos indica excesso de oferta, má localização ou queda turística.

### Utilidades e serviços essenciais

Todo prédio, casa, negócio ou ativo construído paga utilidades: energia, água, saneamento, internet/telecom, gás, coleta e similares.

Empresas de utilidades são ativos estratégicos raros. Não podem ser abertas livremente como negócios comuns. Só podem ser adquiridas por leilão/concessão, compra direta cara ou participação societária.

Concessões exigem reputação limpa. Concessões principais duram cerca de 5 anos no tempo do jogo; menores podem durar cerca de 2 anos.

Se o jogador ou NPC controla concessionária, pode receber desconto nos próprios ativos:

| Concessão | Benefício sugerido |
|---|---:|
| Água | 15% no custo de água |
| Energia | 15% no custo de energia |
| Saneamento | 15% no saneamento |
| Gás | 15% no gás |
| Internet/telecom | 15% no telecom |

### Bancos, crédito e financiamentos

Banco Imperial fica ligado a investimentos, papéis, dividendos e produtos financeiros. Banco IP Patrimônio fica ligado a empréstimos, financiamentos, crédito patrimonial, garantias e cobrança.

Crédito considera patrimônio, renda, risco, capacidade de pagamento, endividamento, garantia, reputação, histórico e nível.

Taxas sugeridas:

| Produto | Taxa sugerida |
|---|---|
| Financiamento imobiliário | mínimo aproximado de 8% ao ano |
| Programas incentivados | 2% a 5% |
| Empréstimo com garantia ótima | cerca de 2% ao mês |
| Garantia/renda boas | 3% a 4% ao mês |
| Garantia fraca/renda fraca/dívida alta | 8% a 12% ao mês |

### Investimentos, papéis e dividendos

Papéis refletem desempenho real das empresas. Empresa bem gerida valoriza ações e aumenta dividendos; empresa mal gerida derruba ações e dividendos.

Falência pode dissolver ou zerar papéis conforme regra. Entrada em leilão, má gestão, dívida, queda regional, turismo e troca de controlador afetam papéis.

Má gestão proposital para derrubar ações gera investigação, multa, perda de reputação, processo, cassação, bloqueio em leilões institucionais e possível prisão.

### Leilões públicos, privados e mercado secundário

Tipos de leilão:

- leilão público imperial;
- leilão privado;
- leilão forçado/execução;
- leilão institucional;
- leilão filantrópico/social.

Terreno público pertence ao Império e só pode ser adquirido por leilão público imperial. Depois da primeira venda, vira ativo privado e entra no mercado secundário.

Ativo privado pode ser comprado diretamente pelo preço cheio pedido pelo proprietário. Oferta abaixo do preço pedido pode abrir disputa privada, permitindo que NPCs ou outros jogadores cubram a proposta.

Leilão comum não exige reputação limpa; usa caixa disponível, limite operacional, estado legal e limite de compra/venda separado. Leilões institucionais, concessões, serviços essenciais e ativos regulados exigem reputação limpa.

Leilão forçado começa em cerca de 50% do valor real. Disputa pode elevar o preço ao valor justo ou acima dele. Consultores podem indicar boas oportunidades.

Concessões principais duram cerca de 5 anos no tempo do jogo. Concessões menores podem durar cerca de 2 anos. Ao final, podem voltar a leilão; reputação suja pode causar perda ou bloqueio de renovação.

### NPCs, personalidades e estratégias

NPCs seguem as mesmas regras do jogador. Personalidade altera decisão, prioridade, timing e risco, mas não quebra regras.

NPC que quebra financeiramente sai do jogo. Novo NPC entra depois com novo nome e personalidade aleatória. NPCs podem provocar o jogador na Gazeta, virar parceiros comerciais ou sociais, e mudar relação ao longo do tempo.

### Governança patrimonial

O Sistema de Governança Patrimonial deve aparecer fisicamente no mapa. Deve ter órgãos reguladores, fiscalização, notificações, processos, penalidades e controle institucional.

O Império vira rival quando o jogador ignora regras, atrasa obrigações, burla sistema, frauda, manipula ou cresce sem organização. Vira aliado quando o jogador paga obrigações, organiza empresas, contrata profissionais, investe socialmente e mantém transparência.

### Penalidades, prisão e gestão assistida

Três notificações graves ignoradas podem gerar prisão de 3 anos no tempo do jogo. Reincidência pode gerar prisão de 5 anos.

Durante prisão, o jogador pode contratar profissionais, pagar dívidas, pagar impostos, pagar multas, regularizar obrigações e manter operações por profissionais.

Risco de falência durante prisão:

| Situação | Risco |
|---|---:|
| Primeira prisão, sem gerente | 10% dos negócios após 2 anos |
| Primeira prisão, com gerente | 5% |
| Reincidência, sem gerente | 30% |
| Reincidência, com gerente | 10% |

### Profissionais, habilidades e educação

Profissionais compensam falta de habilidade do jogador. Quanto melhor o profissional, maior custo, menor risco e maior capacidade operacional.

Profissionais incluem contador, advogado, auditor, gerente, diretor executivo, consultor patrimonial, gestor de investimentos, gestor social, especialista em leilões, especialista em crédito e especialista tributário.

### Filantropia, instituições sociais e títulos

Jogador pode construir, manter ou doar para instituições sociais. Instituições sociais geram reputação, benefícios fiscais, títulos e oportunidades.

Títulos aprovados incluem Benfeitor Local, Amigo da Comunidade, Cidadão da Cidade, Cidadão do Ano, Chave da Cidade, Comendador Estadual, Honra Nacional e Patrono do Desenvolvimento.

Títulos podem gerar desconto em impostos, preferência em disputas, oportunidades, avisos especiais, redução moderada de multas leves, melhores acordos e reputação pública.

### Reputação e relacionamentos

Existem reputações institucional, social, empresarial, regional e com NPCs. Reputação influencia impostos, oportunidades, concessões, NPCs, população, papéis, crédito e Gazeta.

### Gazeta Patrimonial

Gazeta é o módulo oficial 20 e funciona como jornal narrativo do jogo. Deve cobrir leilões, economia, avisos públicos, concessões, eventos, falências, mudanças regionais, prisões, títulos, rivalidades, grandes obras, escândalos, parcerias e projetos sociais.

No MVP, começa como notícias automáticas simples de leilão, construção, falência, título e multa. No pós-MVP, evolui para reportagens, entrevistas, provocações de NPCs, escândalos, cobertura turística/institucional e matérias especiais.

A entidade sugerida é `NewsItem`, com tipo, título, texto, data, envolvidos, importância, módulo de origem e visibilidade.

### Notificações, eventos e alertas

Notificações avisam impostos, dívidas, multas, fiscalização, manutenção, perda de título, leilões, oportunidades, dicas, baixa ocupação, concessões, processos, falências e eventos.

Classificação sugerida: informativa, operacional, estratégica e crítica. Notificações críticas ignoradas alimentam penalidades.

### Precificação, avaliação e negociação

Esta é uma regra transversal, não um módulo oficial separado. Pela taxonomia vigente, fica dentro dos módulos 4 e 13.

Para ativos que geram lucro:

```text
valor de venda = lucro anual líquido × 5
```

Casas e imóveis residenciais simples podem ter aluguel de cerca de 0,5% do valor do imóvel por mês.

NPCs podem pedir 10% ou 20% acima do valor justo. Ativos estratégicos podem ter sobrepreço maior. Consultores devem avisar se o ativo está acima ou abaixo do valor justo.

### Interface, gráficos e manual

O jogo deve ensinar por observação, não por manual gigante. Gráficos ajudam o jogador a entender economia e oportunidades.

Gráficos desejados incluem população por região, ocupação residencial, ocupação hoteleira, demanda reprimida, valor médio dos imóveis, renda por ativo, custos de utilidades, fluxo turístico, papéis, dividendos, reputação, dívidas e leilões ativos.

### Finais, vitória e game over

Finais principais:

- Mestre Imobiliário;
- Mestre Investidor Sênior;
- Patrono Social;
- Imperador IP / Platinador.

Game over pode ocorrer por falência completa, prisão prolongada, reincidência grave, perda total de ativos estratégicos, impossibilidade de pagar obrigações, cassação crítica, abandono sem profissionais ou penalidade institucional máxima.

### Multiplayer futuro

Prioridade inicial: 1 jogador com NPCs. Futuro: 2 jogadores com NPCs. Futuro avançado: até 4 jogadores com 12 NPCs.

A arquitetura não deve ficar presa ao jogador único. Jogador e NPCs devem ser tratados como participantes semelhantes.

## MVP prioritário

O MVP deve provar o ciclo central:

```text
comprar terreno -> construir ativo -> atrair população/demanda -> gerar renda -> pagar custos/impostos -> competir em leilões -> evoluir patrimônio -> enfrentar regras institucionais básicas
```

Escopo mínimo:

- mapa pequeno com regiões e UPT;
- terrenos públicos do Império;
- leilão público simples;
- compra de terreno;
- construção residencial simples;
- construção comercial simples;
- população e demanda básica;
- receita e custos mensais;
- impostos simples;
- notificações básicas;
- NPCs simples competindo em leilões;
- níveis iniciais do jogador;
- banco/crédito básico;
- profissional básico;
- governança básica com multas/notificações;
- Gazeta simples com notícias automáticas.

## Calibração futura

Ainda precisam de calibração numérica:

- valores exatos dos níveis de patrimônio líquido;
- custos por construção;
- UPT por tipo de construção;
- quantidade exata de terrenos por região;
- fórmula final de valorização imobiliária;
- fórmula final de ocupação residencial;
- fórmula final de demanda comercial;
- fórmula detalhada de dividendos;
- tabela de custos de utilidades;
- órgãos finais da Governança Patrimonial;
- profissões e níveis;
- instituições sociais;
- requisitos de títulos;
- critérios de finais;
- quantidade inicial de NPCs no MVP;
- balanceamento por perfil de NPC;
- regiões finais inspiradas em Natal/RN;
- estados visuais finais por ativo.

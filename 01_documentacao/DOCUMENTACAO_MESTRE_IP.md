# IP — Império Patrimonial

## Documento Mestre de Planejamento, Arquitetura e Regras

**Versão:** 0.5 — UI 22A.1.13 consolidada (Cockpit, gavetas recolhíveis, Dashboard, cards de ação), MainHUD/PanelManager removidos, MonthlyCycleProcessor, 282 testes
**Status:** documentação mestre vigente; módulos 1 a 6, 8, 11, 13, 14, 15, 16, 19, 20 e 22 com implementação parcial validada
**Foco atual:** concluir o MVP jogável com núcleo, mapa, terrenos, leilões públicos, construção, população/demanda, negócios simples, NPC patrimonialista, Gazeta simples, notificações, governança básica, banco/crédito e reputação

**Estado validado em 2026-06-05:** 282 testes GUT com 2232 asserts, 22 testes Python, inicialização headless sem erro. UI 22A.1.13 consolidada: Cockpit com indicadores, gavetas recolhíveis, DashboardPanel no LeftDock, painéis no RightDock, estilo mockup. MainHUD/PanelManager/PanelTab removidos do runtime ativo.
Documentação atualizada para refletir o estado real pós-implementação.

---
## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO|SUMARIO_MODULO6_IMPLEMENTACAO]]
- [[PAINEL_IP|PAINEL_IP]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]

## Índices relacionados

- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/regras/_index|Índice de Regras]]

## Módulos oficiais relacionados

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]
- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/estados_visuais|Módulo 5 — Estados Visuais dos Ativos]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação Regional e Localização]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/investimentos|Módulo 12 — Investimentos, Papéis e Dividendos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]
- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais, Habilidades e Educação]]
- [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia, Instituições Sociais e Títulos]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]
- [[docs/modulos/finais|Módulo 23 — Finais, Vitória e Game Over]]
- [[docs/modulos/multiplayer|Módulo 24 — Multiplayer Futuro]]

## Regras relacionadas

- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_turismo|Regras de Turismo]]
- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_utilidades|Regras de Utilidades]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_populacao_demanda|Regras de População]]
# 1. Visão Geral do Projeto

**IP — Império Patrimonial** é um jogo de simulação patrimonial, empresarial, urbana e institucional. O jogador começa pequeno e precisa construir patrimônio, renda, reputação, negócios, investimentos e influência dentro de uma cidade viva, competitiva e regulada.

O jogo combina:

- compra, venda e aluguel de imóveis;
- construção de casas, prédios, hotéis, comércios, empresas e instituições sociais;
- leilões públicos e privados;
- competição com NPCs;
- investimentos em papéis/ações ligados a empresas reais do mundo do jogo;
- sistema bancário, crédito, financiamento e garantias;
- governança, fiscalização, multas, reputação e prisão;
- crescimento urbano baseado em população, demanda, turismo, infraestrutura e vocação regional;
- títulos sociais, filantropia e relacionamento institucional com o Império;
- jornal/notícias narrativas para tornar o mundo vivo.

A proposta central é que o jogador aprenda, de forma divertida, que crescimento patrimonial exige mais do que dinheiro: exige organização, transparência, responsabilidade social, gestão, bons profissionais, cumprimento de obrigações, visão estratégica e relacionamento institucional.

---

# 2. Objetivo Pedagógico e Filosofia de Design

## 2.1 Objetivo pedagógico

O projeto deve ensinar que patrimônio, negócios e investimentos crescem melhor quando estão ligados a:

- organização financeira;
- planejamento de longo prazo;
- gestão de riscos;
- cumprimento regulatório;
- pagamento de impostos, dívidas e obrigações;
- contratação de profissionais conforme a complexidade dos ativos;
- responsabilidade social e construção de reputação;
- leitura de mercado, demanda, localização e ciclos econômicos.

O jogador que crescer de forma desorganizada, atrasar obrigações, ignorar notificações, operar empresas grandes sem equipe adequada ou tentar manipular o sistema deve sofrer consequências: multas, fiscalização, perda de reputação, falência de ativos, bloqueios, processos, prisão e até game over.

O jogador que construir capital institucional, manter reputação limpa, investir em instituições sociais, contratar bons profissionais e cumprir regras deve receber benefícios graduais: melhores oportunidades, menor peso regulatório, descontos, convites, títulos e vantagens estratégicas.

## 2.2 Princípios de design

1. **Realismo jogável**
   As regras devem lembrar a vida real, mas sem ficarem burocráticas demais para o jogador.

2. **Cidade viva**
   A cidade deve crescer, mudar de vocação, se valorizar, se degradar e reagir às decisões de jogadores e NPCs.

3. **Competição justa**
   NPCs e jogador devem viver sob as mesmas regras principais: leilões, limites, impostos, reputação, penalidades, profissionais e falência.

4. **Múltiplos estilos de vitória**
   O jogo deve permitir caminhos diferentes: imobiliário, investidor, filantropo, empresário, institucional ou platinador.

5. **Complexidade progressiva**
   O jogador começa com regras simples e desbloqueia camadas mais profundas conforme cresce.

6. **Profissionais reduzem sobrecarga**
   Quanto maior o patrimônio e a complexidade, mais importante será contratar contador, advogado, gestor, auditor, diretor executivo, consultor patrimonial e gestor social.

7. **Reputação tem efeito prático**
   Títulos e reputação não devem ser apenas cosméticos. Eles afetam oportunidades, fiscalização, impostos, disputas, penalidades e relacionamento institucional.

8. **Sem impunidade automática**
   Títulos e reputação podem aliviar certos efeitos, mas infrações graves, reincidência e fraude devem continuar tendo consequências sérias.

---

# 3. Glossário Oficial

| Termo | Definição |
|---|---|
| **IP** | Nome abreviado do jogo: Império Patrimonial. |
| **Império** | Governo/Estado/União do jogo. Dono original dos terrenos públicos e responsável por concessões, leilões públicos, governança e regras institucionais. |
| **Sistema de Governança Patrimonial** | Área física do mapa com órgãos reguladores, fiscalização, notificações, processos, penalidades e controle institucional. Substitui a ideia genérica de “governo/regulador”. |
| **UPT** | Unidade de Parcela Territorial. Métrica abstrata interna para balancear espaço ocupado por construções e capacidade territorial do mapa. |
| **NPC** | Competidor controlado pelo jogo. Pode ser investidor, imobiliário, filantropo, empresarial, agressivo, conservador etc. |
| **Ativo** | Qualquer bem que pode ter valor: terreno, imóvel, negócio, concessão, papel financeiro, instituição social ou empresa. |
| **Concessão** | Direito temporário de operar serviço essencial ou ativo especial, como água, energia, saneamento, telecom/internet, gás ou transporte estratégico. |
| **Papel / ação** | Participação financeira em empresas relevantes do jogo. Pode valorizar, pagar dividendos ou perder valor conforme desempenho real do ativo/empresa. |
| **Leilão público** | Disputa por terreno ou ativo originalmente pertencente ao Império. |
| **Leilão privado / disputa privada** | Disputa aberta quando alguém oferece por ativo privado e outros participantes podem cobrir a oferta. |
| **Gestão assistida** | Estado em que o jogador tem ações limitadas, especialmente durante prisão ou restrição, dependendo de profissionais contratados. |
| **Gazeta Patrimonial** | Módulo de jornal/notícias/reportagens do jogo. |

> Observação: o termo correto é sempre **UPT**. Qualquer variação como “PT” ou “uptime” deve ser tratada como erro de transcrição.

---

# 4. Estrutura Geral da Arquitetura Modular

A arquitetura do IP deve ser modular. Cada módulo precisa ter regras próprias, mas também comunicar eventos e dados para outros módulos.

## 4.1 Mapa macro dos módulos

1. Núcleo do Jogo
2. Participantes, Jogador e Progressão
3. Mapa, Regiões e UPT
4. Terrenos, Imóveis e Construções
5. Estados Visuais dos Ativos
6. População, Demanda e Crescimento Urbano
7. Vocação Regional e Localização
8. Negócios e Catálogo de Ativos
9. Turismo e Hotelaria
10. Utilidades e Serviços Essenciais
11. Bancos, Crédito e Financiamentos
12. Investimentos, Papéis e Dividendos
13. Leilões Públicos, Privados e Mercado Secundário
14. NPCs, Personalidades e Estratégias
15. Sistema de Governança Patrimonial
16. Penalidades, Prisão e Gestão Assistida
17. Profissionais, Habilidades e Educação
18. Filantropia, Instituições Sociais e Títulos
19. Reputação e Relacionamentos Institucionais
20. Jornal / Gazeta Patrimonial
21. Notificações, Eventos e Alertas
22. Interface, Gráficos e Manual do Jogador
23. Finais, Vitória e Game Over
24. Multiplayer Futuro

---

# 5. Módulo 1 — Núcleo do Jogo

## 5.1 Responsabilidade

Controlar o tempo do jogo, ciclos econômicos, processamento periódico, eventos globais e comunicação entre módulos.

## 5.2 Submódulos

- Calendário e tempo do jogo
- Ciclos mensais
- Ciclos anuais
- Eventos globais
- Processador de renda, custos, impostos e obrigações
- Barramento de eventos entre módulos
- Sistema de salvamento/carregamento

## 5.3 Regras principais

- O jogo deve processar renda, despesas, impostos, dívidas, multas, manutenção e obrigações em ciclos regulares.
- Certos sistemas devem ter ciclos anuais ou sazonais, como turismo e concessões.
- O núcleo deve disparar eventos para módulos específicos: vencimento de imposto, abertura de leilão, aviso de fiscalização, aumento de população, queda de ocupação, notícia da Gazeta etc.

## 5.4 Dependências

O núcleo conversa com todos os módulos. Nenhum módulo deve depender diretamente de outro sem passar por eventos ou interfaces bem definidas, sempre que possível.

---

# 6. Módulo 2 — Participantes, Jogador e Progressão

## 6.1 Responsabilidade

Controlar dados do jogador e dos NPCs: caixa, renda, patrimônio, nível, reputação, títulos, profissionais, ativos, dívidas, limites operacionais e estado legal.

## 6.2 Submódulos

- Perfil do jogador
- Perfil dos NPCs
- Caixa e fluxo financeiro
- Patrimônio líquido
- Renda líquida mensal
- Níveis de progressão
- Limites operacionais
- Estado legal/reputacional

## 6.3 Níveis por renda líquida mensal

| Renda líquida mensal | Nível sugerido | Perfil |
|---:|---|---|
| R$ 10.000 | Aprendiz / Microempresário Autônomo | Início estruturado |
| R$ 100.000 | Bronze / Pequeno Empresário | Pequena operação empresarial |
| R$ 500.000 | Prata / Empresário Nível 2 | Operação intermediária |
| R$ 1.000.000 | Ouro / Empresário Nível 3 / Gestor Organizado | Operação complexa |

## 6.4 Progressão por patrimônio

Além da renda, o jogo deve criar uma trilha de patrimônio líquido. Essa trilha ainda precisa ser calibrada numericamente, mas deve afetar:

- acesso a negócios maiores;
- capacidade de crédito;
- visibilidade institucional;
- pressão fiscal e regulatória;
- acesso a profissionais melhores;
- convites para eventos e títulos;
- reputação entre NPCs.

## 6.5 Limites operacionais por nível

### Leilões comuns

| Nível | Leilões de compra ativos | Leilões de venda ativos |
|---|---:|---:|
| Aprendiz / Microempresário | 1 | 1 |
| Bronze / Pequeno Empresário | 2 | 2 |
| Prata ou superior | 3 | 3 |
| Com profissional especializado — nível extra 1 | 4 | 4 |
| Com profissional especializado — nível extra 2 | 5 | 5 |

Regras:

- O limite de compra e venda deve ser separado.
- Quando o participante atinge o limite de leilões de venda, seus outros imóveis/negócios não podem receber novas propostas ou entrar em disputa até liberar capacidade.
- Leilões comuns não exigem reputação limpa como pré-requisito institucional, mas o participante precisa ter condição real de pagar e honrar o lance.
- Leilões institucionais, concessões e serviços essenciais exigem reputação limpa.

### Investimentos em papéis

| Estágio | Limite de ações/papéis |
|---|---:|
| Inicial | até 100 ações variadas |
| Intermediário | até 500 ações variadas |
| Avançado | até 1.000 ações variadas |
| Com profissional especializado — nível 1 | até 5.000 ações |
| Com profissional especializado — nível 2 | até 10.000 ações |

Regras:

- O limite vale para jogador e NPCs.
- Profissionais desbloqueiam limites maiores.
- Esse limite ajuda a impedir que o jogador domine o mercado financeiro cedo demais.

---

# 7. Módulo 3 — Mapa, Regiões e UPT

## 7.1 Responsabilidade

Controlar a estrutura territorial do jogo, regiões, terrenos, capacidade máxima, vocações regionais, desbloqueio de áreas e uso de UPT.

## 7.2 UPT — Unidade de Parcela Territorial

A UPT é uma métrica abstrata de ocupação territorial usada para balanceamento interno do mapa.

- Uma construção que ocupa 1 UPT consome uma parcela básica de espaço.
- Uma construção que ocupa 2 UPT consome o dobro dessa unidade.
- Uma construção que ocupa 10 UPT consome dez vezes essa unidade.
- A porcentagem real do mapa pode ser calculada dividindo UPT ocupadas pelo total de UPTs do mapa.

Exemplo:

> 10 UPT em um mapa de 11.000 UPT = 0,0909% do território de referência.

## 7.3 Escala territorial definida

Referência atual de balanceamento:

| Elemento | Referência |
|---|---:|
| Total de referência do mapa | cerca de 11.000 UPT |
| Território econômico/jogável | cerca de 70% a 78% |
| Infraestrutura, vias, parques, rios, pontes, órgãos e áreas técnicas | cerca de 22% a 30% |
| Lotes jogáveis estimados | cerca de 1.900 a 2.000 |
| Construções econômicas ativas no late game | cerca de 1.250 a 1.590 |
| População urbana final aproximada | cerca de 1.000.000 habitantes |
| Capacidade hoteleira máxima | cerca de 60.000 acomodações/quartos |
| Rotatividade turística anual | cerca de 2.000.000 turistas/ano |

## 7.4 Mapa inspirado em Natal/RN

O mapa deve ser inspirado em Natal/RN, mas com nomes fictícios e identidade própria. Elementos desejados:

- praias;
- bairros fictícios;
- áreas turísticas;
- rios;
- pontes;
- zonas residenciais;
- zonas comerciais;
- polos logísticos;
- aeroporto;
- porto/navios;
- ferrovias;
- áreas institucionais;
- áreas de desenvolvimento futuro.

## 7.5 Áreas desbloqueáveis

Regras:

- Áreas bloqueadas não disponibilizam seus terrenos para leilão até serem desbloqueadas.
- Quando uma área é desbloqueada, o Império não deve anunciar todos os terrenos de uma vez.
- Inicialmente, o Império anuncia poucos terrenos — idealmente 3 — e esses terrenos devem ser os piores ou menos estratégicos da área.
- Terrenos melhores ficam disponíveis para convocação de leilão quando jogador ou NPC clica e manifesta interesse.
- Com reputação e títulos maiores, o jogador pode receber avisos diferenciados sobre terrenos melhores disponíveis.

## 7.6 Submódulos

- Registro de regiões
- Registro de terrenos
- UPT total e UPT ocupada
- Área bloqueada/desbloqueada
- Vocação atual da região
- Classe de localização
- Infraestrutura regional
- Capacidade residencial
- Capacidade turística
- Mapa visual

---

# 8. Módulo 4 — Terrenos, Imóveis e Construções

## 8.1 Responsabilidade

Controlar aquisição, construção, reforma, expansão, manutenção, abandono, interdição, leilão e venda de imóveis e ativos físicos.

## 8.2 Tipos de ativos físicos

- Terrenos vazios
- Casas
- Condomínios residenciais
- Prédios comerciais
- Hotéis
- Restaurantes
- Lojas
- Hipermercados
- Oficinas
- Concessionárias
- Galpões logísticos
- Centros de distribuição
- Instituições sociais
- Prédios públicos/institucionais
- Empresas de utilidades
- Aeroportos, portos, ferrovias e transportes estratégicos

## 8.3 Regra de propriedade inicial dos terrenos

- Todos os terrenos iniciais pertencem originalmente ao Império.
- Terrenos públicos só podem ser adquiridos por leilão público.
- Depois que um terreno é adquirido por jogador ou NPC, ele vira propriedade privada.
- Imóveis, negócios e terrenos privatizados podem ser comprados diretamente do proprietário pelo preço cheio pedido ou por oferta negociada.
- Oferta abaixo do preço pedido pode abrir disputa privada se outros participantes cobrirem a oferta.

## 8.4 Construção e evolução

Cada construção deve ter:

- tipo;
- nível;
- custo de construção;
- tempo de construção;
- UPT ocupada;
- capacidade de moradores, hóspedes, clientes ou produção;
- consumo de utilidades;
- custo de manutenção;
- receita potencial;
- dependências de população, turismo, logística ou infraestrutura;
- impacto regional;
- estado visual.

## 8.5 Estados visuais obrigatórios

Os 6 estados visuais de construção/ativo são essenciais:

| Estado | Descrição | Efeitos |
|---|---|---|
| 1. Terreno vazio | Lote disponível ou sem construção | Pode iniciar construção ou leilão |
| 2. Obra em andamento | Construção ainda não concluída | Não gera receita plena; consome recursos |
| 3. Construção concluída/ativa | Ativo operacional | Gera renda conforme demanda e gestão |
| 4. Reformada/ampliada/premium | Ativo melhorado | Maior valor, renda, atratividade e reputação |
| 5. Abandonado/fechado/degradado | Ativo sem operação adequada | Reduz valor, renda e atratividade regional |
| 6. Em leilão/interditado/recuperação | Ativo sob disputa, bloqueio ou execução | Pode ter venda forçada, restrição de uso ou recuperação |

Esses estados devem impactar a leitura visual do mapa e se conectar a manutenção, leilões, decadência regional, notificações, governança e notícias.

---

# 9. Módulo 5 — População, Demanda e Crescimento Urbano

## 9.1 Responsabilidade

Controlar crescimento populacional, ocupação residencial, demanda por comércio, demanda por serviços, desenvolvimento urbano e mudança de vocação regional.

## 9.2 Princípio central

A cidade não deve ser estática. Ela deve se desenvolver conforme:

- moradias construídas;
- população atraída;
- empregos gerados;
- comércio disponível;
- infraestrutura;
- serviços essenciais;
- turismo;
- logística;
- segurança/reputação regional;
- investimentos de jogador e NPCs.

## 9.3 Regra inspirada em Monopoly Tycoon

O crescimento urbano deve seguir a lógica:

1. Construir habitação atrai população.
2. População cria demanda por pequenos comércios e serviços.
3. Comércio e serviços geram renda, empregos e fluxo.
4. Infraestrutura melhora a região.
5. Regiões amadurecidas permitem negócios maiores.
6. Grandes negócios aumentam valor, fluxo e complexidade.

Negócios em áreas sem população não devem gerar boa renda, exceto negócios que dependem mais de logística, conexões externas, turismo ou demanda empresarial.

## 9.4 Capacidade residencial

A capacidade de moradores deve ser calculada com base nos terrenos disponíveis e no maior potencial residencial possível de cada terreno/área.

Variáveis:

- tipo de construção;
- nível da construção;
- número de unidades;
- pessoas por unidade;
- ocupação real;
- localização;
- infraestrutura;
- atratividade regional.

## 9.5 Condomínios e prédios residenciais premium

Escala aprovada:

- condomínios/prédios premium começam em cerca de 40 apartamentos;
- podem chegar a 500 apartamentos no nível máximo;
- média de 4 pessoas por apartamento;
- um condomínio nível 5 com 500 apartamentos comporta cerca de 2.000 moradores.

A referência de 1.000.000 de habitantes equivale aproximadamente a 500 condomínios nível 5, mas isso é apenas uma régua de capacidade territorial, não uma distribuição literal obrigatória.

## 9.6 Mudança de vocação regional

Regiões podem mudar ao longo do jogo.

### Evolução positiva

Uma área inicialmente residencial pode virar:

- mista;
- comercial;
- turística;
- empresarial;
- polo logístico;
- polo premium.

Fatores de evolução:

- aumento de população;
- construção de negócios;
- melhoria de infraestrutura;
- fluxo de turistas;
- transporte;
- presença de serviços essenciais;
- reputação regional;
- investimentos públicos/privados.

### Degradação

Regiões lucrativas podem perder valor se:

- negócios fecharem;
- empresas falirem;
- imóveis ficarem abandonados;
- vacância aumentar;
- fluxo cair;
- investimentos migrarem;
- serviços essenciais piorarem;
- turismo reduzir;
- criminalidade/fiscalização/problemas institucionais aumentarem.

Efeitos da degradação:

- queda de aluguel;
- queda no valor dos imóveis;
- queda de ocupação;
- redução de fluxo;
- menor renda dos negócios;
- maior risco de abandono e leilão.

---

# 10. Módulo 6 — Vocação Regional e Localização

## 10.1 Responsabilidade

Avaliar se uma região é adequada para determinado tipo de ativo ou negócio.

## 10.2 Classificação de localização

A classificação aprovada deve usar classes:

| Classe | Significado |
|---|---|
| **S** | Localização excepcional, altamente estratégica |
| **A** | Localização muito boa |
| **B** | Localização boa/moderada |
| **C** | Localização fraca ou dependente de melhorias |
| **D** | Localização ruim para aquele tipo de negócio |

## 10.3 Aplicações

A classificação deve servir para:

- hotéis;
- hipermercados;
- grandes negócios;
- galpões logísticos;
- centros de distribuição;
- comércio turístico;
- imóveis residenciais premium;
- concessões e infraestrutura;
- consultoria profissional.

## 10.4 Critérios de avaliação

- população local;
- renda média regional;
- fluxo de pessoas;
- turismo;
- proximidade de praia ou atrativo turístico;
- infraestrutura;
- transporte;
- concorrência;
- vocação regional;
- serviços essenciais;
- logística;
- potencial de crescimento;
- risco de degradação.

## 10.5 Uso por profissionais

Consultores e gestores patrimoniais devem orientar o jogador dizendo, por exemplo:

- “Região classe S para hotelaria turística.”
- “Região classe C para hipermercado: população ainda insuficiente.”
- “Região classe A para galpão logístico por estar próxima da via principal e do porto.”
- “Terreno promissor, mas depende de crescimento populacional nos próximos ciclos.”

---

# 11. Módulo 7 — Negócios e Catálogo de Ativos

## 11.1 Responsabilidade

Controlar todos os negócios disponíveis para construção, compra, venda, operação, falência, expansão e listagem em papéis.

## 11.2 Princípios

- Negócios pequenos devem ser simples no início.
- Negócios médios e grandes exigem mais profissionais, custos, obrigações e risco.
- Negócios não devem começar na rentabilidade máxima.
- Rentabilidade deve amadurecer conforme população, demanda, infraestrutura e ecossistema regional.

## 11.3 Exemplos de negócios

- Mercearia
- Loja pequena
- Restaurante
- Oficina
- Loja média
- Hipermercado
- Hotel
- Galpão logístico
- Centro de distribuição
- Concessionária
- Banco
- Empresa de tecnologia
- Empresa de crédito
- Serviços essenciais

Negócios como **JDTech** e **JDCredVIP** devem funcionar como negócios comuns do catálogo, com mesmo nível de detalhamento dos demais. A intenção principal é branding, identidade e divulgação, não criar privilégio ou complexidade excessiva para esses negócios.

## 11.4 Maturação de negócios

A rentabilidade deve depender de:

- população;
- renda regional;
- fluxo;
- turismo;
- concorrência;
- logística;
- infraestrutura;
- vocação regional;
- qualidade da gestão;
- profissionais contratados;
- manutenção;
- reputação do proprietário;
- fase econômica do jogo.

## 11.5 Negócios listáveis em papéis

Apenas negócios grandes, estratégicos ou nível 5 devem ter papéis/ações disponíveis.

Exemplos:

- hotéis nível 5;
- redes de hotéis;
- oficinas grandes;
- concessionárias;
- galpões logísticos relevantes;
- centros de distribuição;
- bancos;
- concessionárias de serviços essenciais;
- grandes empresas comerciais;
- empresas de tecnologia relevantes.

Regras:

- Papéis podem ficar disponíveis no mercado mesmo sem serem totalmente comprados.
- Papéis só geram caixa de investimento quando vendidos.
- O proprietário pode bancar custos com caixa próprio até o negócio amadurecer.

---

# 12. Módulo 8 — Turismo e Hotelaria

## 12.1 Responsabilidade

Controlar demanda turística, hotelaria, sazonalidade, ocupação, receita, consumo de utilidades, impacto em negócios turísticos e valorização regional.

## 12.2 Capacidade turística

Referências aprovadas:

- estrutura completa do mapa deve comportar cerca de 60.000 acomodações/quartos hoteleiros;
- rotatividade turística anual de cerca de 2.000.000 de turistas;
- média de 4 pessoas por quarto/apartamento de hotel.

## 12.3 Hotel 4 estrelas como referência

Hotel 4 estrelas deve ter cerca de:

- 240 apartamentos/quartos;
- média de 4 pessoas por quarto;
- capacidade aproximada de 960 hóspedes quando cheio.

Hotéis 1, 2 e 3 estrelas devem ter capacidade menor. Hotéis 5 estrelas devem ter capacidade maior e/ou maior diária, dependendo do balanceamento.

## 12.4 Localização de hotéis

Hotéis dependem fortemente de localização turística.

Regras:

- Construir hotel no meio da cidade ou em região sem atrativos turísticos deve ser permitido, mas a ocupação turística será baixa ou quase nula.
- Hotéis performam melhor em áreas de praia, regiões turísticas, perto de praças relevantes, eventos, aeroporto, porto turístico, comércio turístico e pontos de interesse.
- A localização afeta ocupação, receita, demanda reprimida, valorização, dividendos e risco de prejuízo.

## 12.5 Sazonalidade do turismo

Ciclo anual definido:

| Período | Ocupação aproximada |
|---|---:|
| Alta estação / verão / fim de ano | 90% a 100% |
| Demanda excedente | ocorre quando 100% constante indica fila/demanda reprimida |
| Pós-verão | queda para cerca de 50% |
| Baixa estação | 20% a 25% |
| Meio do ano / férias / feriados | 40% a 50% |
| Retorno à baixa | 20% a 25% |
| Subida gradual para fim de ano | até 90% a 100% |

## 12.6 Demanda reprimida

- Ocupação constante de 100% indica demanda reprimida.
- Demanda reprimida sinaliza oportunidade para construir novos hotéis.
- Ocupação de 90% a 95% indica mercado forte, mas ainda atendido.
- Ocupação baixa por vários ciclos indica excesso de oferta, localização ruim ou queda turística.

## 12.7 Integrações

Turismo deve afetar e ser afetado por:

- hotéis;
- restaurantes;
- comércio turístico;
- aeroportos;
- portos/navios;
- ferrovias;
- transporte urbano;
- eventos;
- praias;
- serviços essenciais;
- segurança/reputação regional;
- gráficos econômicos;
- papéis de empresas turísticas.

---

# 13. Módulo 9 — Utilidades e Serviços Essenciais

## 13.1 Responsabilidade

Controlar custos e demanda por energia, água, saneamento, telecom/internet, gás, coleta e outros serviços essenciais.

## 13.2 Regra geral

Todo prédio, negócio, casa ou ativo construído deve pagar custos periódicos de utilidades conforme:

- tipo de ativo;
- porte;
- nível;
- consumo;
- região;
- ocupação;
- eficiência;
- qualidade do serviço.

## 13.3 Empresas prestadoras

Empresas de utilidades/serviços essenciais são ativos especiais e raros.

Exemplos:

- companhia de energia;
- companhia de água;
- saneamento;
- telecom/internet;
- gás;
- coleta/resíduos;
- transporte essencial.

Regras:

- Só podem ser adquiridas por leilão/concessão ou compra direta do proprietário pelo valor pedido, normalmente muito alto.
- Leilões e concessões de serviços essenciais exigem reputação limpa.
- Se o controlador sujar reputação, pode perder concessões.
- Concessões devem ser temporárias e voltar a leilão.
- Referência: 5 anos no tempo do jogo para concessões principais; 2 anos pode servir para concessões menores ou contratos temporários.

## 13.4 Demanda por utilidades

A demanda cresce conforme:

- população;
- quantidade de casas e prédios;
- comércio;
- indústria/logística;
- turismo;
- hotéis;
- porte dos negócios;
- crescimento regional.

## 13.5 Sinergia de propriedade

Se jogador ou NPC controla uma concessionária de serviço essencial, recebe desconto nos custos fixos daquele serviço em seus próprios ativos.

Referência inicial:

| Concessão controlada | Benefício sugerido |
|---|---:|
| Água | cerca de 15% de desconto no custo de água dos próprios ativos |
| Energia | cerca de 15% de desconto no custo de energia |
| Saneamento | cerca de 15% de desconto no custo de saneamento |
| Gás | cerca de 15% de desconto no custo de gás |
| Internet/telecom | cerca de 15% de desconto no custo de telecom |

Regras:

- O desconto não elimina totalmente a despesa.
- O desconto exige controle/participação majoritária.
- Papéis minoritários geram dividendos, mas não dão desconto operacional.
- Boa gestão pode melhorar o desconto.
- Má gestão pode reduzir o desconto.
- Prisão ou penalidades pessoais não reduzem automaticamente o desconto se a empresa continua funcional, mas podem afetar concessão, governança e reputação.

---

# 14. Módulo 11 — Bancos, Crédito e Financiamentos

## 14.1 Responsabilidade

Controlar empréstimos, financiamentos, garantias, análise de risco, programas públicos/incentivados e cobrança.

Estado implementado atual: o MVP bancário roda por `BankProcessor`, com análise de crédito, score 0-100, empréstimos, financiamentos, garantias básicas, amortização SAC, cobrança mensal, inadimplência, bloqueio de crédito, eventos publicados pelo `GameState` e painel genérico `BankPanel.tscn` para score, risco, dívida e contratos ativos.

## 14.2 Separação bancária definida

### Banco Imperial

Associado a:

- investimentos;
- papéis financeiros;
- regras de mercado;
- dividendos;
- carteiras;
- produtos financeiros de investimento.

### Banco IP Patrimônio

Associado a:

- empréstimos;
- financiamentos;
- crédito patrimonial;
- garantias;
- programas de crédito;
- análise de risco;
- cobrança.

## 14.3 Critérios de crédito

Empréstimos/programas devem considerar:

- valor patrimonial;
- renda;
- risco;
- capacidade de pagamento;
- endividamento;
- garantia;
- reputação;
- histórico de pagamentos;
- nível do jogador;
- tipo de operação.

Jogadores com pouco patrimônio, mas renda comprovada, podem receber valor mínimo inicial.

## 14.4 Taxas de juros

### Financiamento imobiliário

- Taxa mínima aproximada: 8% ao ano.

### Programas públicos/incentivados

- Taxas mais baixas conforme regra específica.
- Referência: 2% a 5%, conforme patrimônio, risco e programa.

### Empréstimos com garantia

| Situação | Taxa sugerida |
|---|---:|
| Garantia e renda ótimas | cerca de 2% ao mês |
| Garantia e renda boas | cerca de 3% a 4% ao mês |
| Garantia fraca, renda fraca e dívidas altas | cerca de 8% a 12% ao mês |

## 14.5 Integrações

O crédito deve conversar com:

- patrimônio;
- renda líquida;
- reputação;
- dívidas;
- leilões;
- construção;
- negócios;
- Banco Imperial;
- Sistema de Governança Patrimonial;
- notificações.

---

# 15. Módulo 12 — Investimentos, Papéis e Dividendos

## 15.1 Responsabilidade

Controlar mercado financeiro do jogo, ações, papéis, dividendos, valorização, desvalorização, risco, volatilidade e eventos corporativos.

## 15.2 Princípio central

Papéis devem estar ligados ao desempenho real das empresas do jogo.

Se a empresa vai bem:

- ações valorizam;
- dividendos aumentam;
- confiança cresce;
- demanda pelos papéis aumenta.

Se a empresa vai mal:

- papéis caem;
- dividendos diminuem;
- investidores perdem confiança;
- pode haver investigação, leilão, recuperação ou falência.

Se falir definitivamente:

- papéis podem perder valor real ou serem dissolvidos conforme regra.

## 15.3 Eventos que afetam papéis

- lucro operacional;
- prejuízo;
- expansão;
- reforma;
- má gestão;
- falta de pagamento;
- execução de garantia;
- entrada em leilão;
- troca de controlador;
- melhoria de gestão após leilão;
- turismo sazonal;
- queda regional;
- crescimento populacional;
- novas concessões;
- cassação de concessão;
- escândalos ou penalidades.

## 15.4 Controle societário e concorrência

Jogador ou NPC pode comprar controle de empresa/prédio/concessão com papéis negociados e tomar decisões que afetem o valor dos papéis.

Isso permite estratégia, mas precisa de governança para evitar exploit.

## 15.5 Liquidação, demolição e compensação

Se controlador demolir ou liquidar ativo listado:

- investidores devem receber valor correspondente ao valor de liquidação ou valor justo definido pela regra no momento;
- não devem simplesmente perder tudo sem processo;
- a operação pode exigir aprovação, notificação e registro institucional.

## 15.6 Má gestão proposital e manipulação

Se controlador gerir mal propositalmente para derrubar preço de ações e prejudicar concorrentes:

Possíveis consequências:

- investigação;
- multa;
- perda de reputação;
- processo;
- ação do Sistema de Governança Patrimonial;
- cassação de concessão;
- bloqueio em leilões institucionais;
- penalidade grave;
- risco de prisão em reincidência ou fraude grave.

---

# 16. Módulo 12 — Leilões Públicos, Privados e Mercado Secundário

## 16.1 Responsabilidade

Controlar leilões públicos, privados, institucionais, concessões, disputas de compra, execução de ativos e mercado secundário.

## 16.2 Tipos de leilão

| Tipo | Descrição |
|---|---|
| Leilão público imperial | Terrenos/ativos originalmente do Império |
| Leilão privado | Disputa por ativo de jogador ou NPC após oferta abaixo ou concorrência |
| Leilão forçado/execução | Ativo tomado por dívida, falência, multa ou má gestão |
| Leilão institucional | Concessões e ativos especiais, exige reputação limpa |
| Leilão filantrópico/social | Projetos ou instituições sociais, pode exigir reputação e títulos |

## 16.3 Terrenos públicos

- Pertencem originalmente ao Império.
- Só são adquiridos por leilão público.
- Áreas desbloqueadas liberam terrenos para leilão.
- Nem todos os terrenos ficam em leilão ativo ao mesmo tempo.
- O jogador/NPC pode clicar em terreno disponível e convocar leilão.
- O Império pode anunciar lotes em oportunidades públicas.

## 16.4 Estratégia do Império nos leilões públicos

Ao desbloquear nova área:

- o Império anuncia inicialmente poucos terrenos;
- idealmente 3;
- esses terrenos devem ser piores ou menos estratégicos;
- terrenos melhores ficam menos divulgados;
- participantes mais reputados podem receber avisos especiais.

Isso cria uma relação ambígua com o Império:

- no início, o sistema parece desfavorável;
- com reputação e títulos, o jogador aprende a usar o sistema melhor.

## 16.5 Leilão privado

Quando há oferta por ativo privado:

- o dono pode aceitar a oferta;
- se a oferta for abaixo do preço pedido, pode abrir disputa;
- outros NPCs/jogadores podem cobrir;
- quem quiser evitar disputa pode pagar preço cheio pedido pelo proprietário.

Notificação exemplo:

> “A casa X entrou em disputa privada.”

## 16.6 Leilões forçados

Em leilões forçados/execução:

- lance inicial deve começar em cerca de 50% do valor real do imóvel;
- pode subir conforme disputa;
- pode chegar ao valor justo ou passar dele se houver muito interesse;
- credores, multas e dívidas devem ser pagos conforme prioridade.

## 16.7 Consultores e oportunidades

Em fases avançadas, profissionais especialistas podem avisar quando um terreno, imóvel ou negócio em leilão for boa oportunidade.

Eles devem avaliar:

- preço vs valor justo;
- localização;
- região;
- potencial de valorização;
- demanda;
- risco;
- concorrência;
- classe da localização;
- potencial de negócio.

---

# 17. Módulo 13 — NPCs, Personalidades e Estratégias

## 17.1 Responsabilidade

Controlar competidores, perfis, decisões, evolução, falência, entrada de novos NPCs, rivalidades, parcerias e falas públicas.

## 17.2 Regra central de igualdade

NPCs devem viver sob as mesmas regras do jogador:

- limites de leilão;
- limites de papéis;
- reputação;
- penalidades;
- concessões;
- impostos;
- profissionais;
- falência;
- risco;
- obrigações.

A diferença é a eficiência programada por perfil, que melhora conforme o NPC evolui.

## 17.3 Perfis de NPC

Exemplos:

- NPC investidor;
- NPC imobiliário;
- NPC filantropo;
- NPC empresarial;
- NPC institucional;
- NPC agressivo em leilões;
- NPC conservador;
- NPC especulador;
- NPC gestor organizado;
- NPC problemático/legalmente arriscado.

Todos devem ser competitivos em várias áreas, mas cada um deve ter força maior no próprio perfil.

## 17.4 Eficiência por perfil

- NPC patrimonial melhora eficiência em imóveis e compra/venda.
- NPC investidor melhora decisões em papéis e dividendos.
- NPC filantropo melhora títulos e reputação social.
- NPC empresarial melhora gestão de negócios.
- NPC institucional melhora relação com o Império.

## 17.5 Falência e substituição

- NPC que quebrar financeiramente sai do jogo.
- Depois, outro NPC entra com novo nome e personalidade aleatória.
- O novo NPC não precisa ter o mesmo perfil do anterior.

## 17.6 Informações visíveis ao jogador

Ao clicar em ativo pertencente a NPC, o jogador deve poder ver:

- nome do NPC;
- perfil principal;
- características principais;
- relação com o jogador;
- reputação geral;
- talvez principais títulos ou sinais de força.

## 17.7 Rivalidade narrativa

NPCs podem provocar jogador e outros competidores por entrevistas e falas públicas.

Exemplos:

- “Mais sorte da próxima vez, Janilson.”
- “Ele acha que será dono da cidade, mas ainda falta muito chão.”
- “Esse leilão mostrou quem realmente entende de patrimônio.”

Essas falas devem aparecer na Gazeta Patrimonial, principalmente após:

- vitória em leilão;
- conquista de título;
- grande compra;
- rivalidade direta;
- falência de adversário;
- inauguração de obra relevante.

## 17.8 Parcerias

NPCs podem virar parceiros comerciais ou sociais.

Parcerias podem surgir quando:

- jogador e NPC participam dos mesmos negócios por ações/cotas;
- um investe em empresa do outro;
- cooperam em instituições sociais;
- fazem doações para projetos um do outro;
- não prejudicam operações importantes;
- compartilham múltiplos negócios.

Exemplo de regra:

- Se houver envolvimento conjunto em três negócios, o NPC pode considerar o jogador parceiro comercial.

Relações não são fixas: rival hoje pode virar parceiro amanhã.

---

# 18. Módulo 14 — Sistema de Governança Patrimonial

## 18.1 Responsabilidade

Controlar órgãos institucionais, fiscalização, notificações, processos, penalidades, concessões, reputação regulatória e relação do jogador com o Império.

## 18.2 Representação física no mapa

O Sistema de Governança Patrimonial deve aparecer como área física no mapa, com prédios específicos.

Possíveis prédios:

- Agência Tributária Imperial;
- Junta de Regularização Patrimonial;
- Tribunal Patrimonial;
- Agência de Concessões e Serviços Essenciais;
- Departamento de Fiscalização Empresarial;
- Cartório/Registro de Imóveis;
- Câmara de Títulos e Mérito Social;
- Centro de Mediação e Acordos;
- Unidade de Execução e Leilões Forçados.

Essa representação física dá realismo, identidade e originalidade ao jogo.

## 18.3 Relação com o jogador

O Império pode ser rival ou aliado institucional.

### Quando vira rival

- jogador ignora regras;
- atrasa obrigações;
- burla sistema;
- acumula irregularidades;
- cresce patrimônio sem organização;
- não investe em responsabilidade social;
- frauda ou manipula empresas/papéis;
- reincide em infrações.

Efeitos:

- maior fiscalização;
- multas maiores;
- bloqueios;
- risco de processo;
- perda de concessões;
- restrições em leilões;
- prisão;
- game over em casos extremos.

### Quando vira aliado

- jogador cumpre regras;
- paga impostos;
- organiza empresas;
- contrata profissionais;
- mantém reputação;
- investe em instituições sociais;
- conquista títulos;
- responde notificações;
- mantém transparência.

Efeitos:

- melhor tratamento institucional;
- oportunidades melhores;
- convites;
- redução gradual de peso fiscal/regulatório;
- melhores acordos;
- avisos privilegiados;
- preferência em certas disputas.

## 18.4 Sem impunidade

Títulos e reputação podem aliviar certos efeitos, mas não anulam crimes ou infrações graves.

Infrações graves e reincidência continuam podendo gerar:

- multa;
- prisão;
- perda de reputação;
- cassação;
- falência;
- game over.

## 18.5 Estado implementado atual

O código atual já possui uma camada funcional parcial de governança em `scripts/core/governance_processor.gd`.

Essa camada executa no ciclo mensal por meio do `GameState.advance_day()` e processa jogador e NPCs:

- multas por contas pendentes de meses anteriores;
- penalidade de reputação institucional por atraso;
- bônus institucional por mês limpo;
- escalada de estado legal;
- multa por ausência de profissionais obrigatórios.

O `GameState` aplica os efeitos no participante, emite eventos de multa/mudança de estado legal e a UI já possui painel genérico de Governança no `RightDock`.

Ainda continuam pendentes órgãos físicos, processos completos, acordos, fiscalização narrativa, concessões reguladas completas e histórico institucional.

---

# 19. Módulo 15 — Penalidades, Prisão e Gestão Assistida

## 19.1 Responsabilidade

Controlar infrações, notificações ignoradas, multas, prisões, reincidência, restrições, gestão assistida e consequências sobre negócios.

## 19.2 Regra base de notificações ignoradas

Casos graves:

- 3 notificações ignoradas podem gerar prisão de 3 anos no tempo do jogo.
- Reincidência pode gerar prisão de 5 anos no tempo do jogo.

## 19.3 Modo prisão

Durante prisão, o jogador terá ações limitadas.

Ações permitidas:

- contratar profissionais;
- pagar dívidas;
- pagar impostos;
- pagar multas;
- regularizar obrigações;
- manter operações por meio de profissionais.

Profissionais qualificados, como diretoria executiva, podem manter operações e até comprar alguns negócios sob vigilância do Sistema de Governança Patrimonial.

## 19.4 Falência de negócios durante prisão

### Primeira prisão grave — 3 anos

| Situação | Falência após 2 anos preso |
|---|---:|
| Sem gerente/profissional adequado | cerca de 10% dos negócios |
| Com gerente/profissional adequado | cerca de 5% dos negócios |

### Reincidência — 5 anos

| Situação | Falência durante período preso |
|---|---:|
| Sem gerente/profissional adequado | cerca de 30% dos negócios |
| Com gerente/profissional adequado | cerca de 10% dos negócios |

## 19.5 Ausência de profissionais

Durante prisão ou restrição:

- sem contador, o jogador precisa cumprir manualmente obrigações fiscais/declarações;
- se falhar, acumula multas e punições;
- sem auditoria, aumenta risco de irregularidades serem descobertas;
- sem diretor executivo, empresas maiores podem quebrar e ir a leilão;

## 19.6 Estado implementado atual

O código atual já possui penalidades operacionais parciais por estado legal e restrições em `Participant`.

Estados legais ativos:

- `regular`;
- `notificado`;
- `restrito`;
- `bloqueado`;
- `falido`.

Restrições aplicadas em código:

- bloqueio de concessões;
- bloqueio de crédito;
- bloqueio de leilões;
- bloqueio de investimentos/papéis.

`Participant.can_start_operation()` valida essas restrições antes de operações relevantes. `GovernanceProcessor` pode escalar estado legal por reincidência e `BankProcessor` pode aplicar restrição de crédito por inadimplência.

Prisões, gestão assistida, execução judicial, falência durante prisão e leilões forçados ainda são planejamento.
- sem advogado, a pena pode aumentar em mais 2 ou 3 anos;
- ausência de profissionais pode levar a falência, aumento de pena e game over.

## 19.6 Gestão assistida como ecossistema próprio

Penalidades, prisão e gestão assistida devem formar um módulo/ecossistema dedicado, não apenas uma tela de punição.

Elementos:

- estado legal do jogador;
- permissões limitadas;
- profissionais habilitados;
- risco de falência;
- obrigações pendentes;
- notificações críticas;
- processos em andamento;
- possibilidade de acordos;
- risco de reincidência;
- impacto na reputação;
- impacto em concessões e títulos.

---

# 20. Módulo 16 — Profissionais, Habilidades e Educação

## 20.1 Responsabilidade

Controlar contratação de profissionais, níveis, custos, habilidades do jogador, cursos, escolas e desbloqueios.

## 20.2 Profissionais como compensação de habilidade

Profissionais qualificados podem compensar falta de habilidades/cursos do jogador em todos os níveis, desde que respeitado o balanceamento de custo, risco e complexidade.

Quanto melhor o profissional:

- maior o custo;
- menor o risco;
- maior a capacidade de operar ativos complexos;
- melhores dicas e oportunidades;
- mais automação de obrigações;
- mais proteção em períodos de restrição.

## 20.3 Educação e habilidades do jogador

Escolas/educação podem ter aba de:

- matrícula;
- cursos;
- treinamento;
- soft skills;
- habilidades de gestão;
- desbloqueio de construções;
- desbloqueio de negócios.

Exemplo:

- treinamento para permitir construções nível 2;
- depois nível 3;
- depois níveis superiores.

## 20.4 Contadores

Regra aprovada:

- Contador não é essencial para negócios pequenos de primeiro nível.
- O jogador pode cuidar manualmente dessas obrigações, como MEI/autônomo.
- A partir de negócios de segundo nível para cima, contador passa a ser obrigatório.

Níveis sugeridos:

| Nível | Uso |
|---|---|
| Contador nível 1 | Pequenos negócios nível 2 |
| Contador nível 2 | Operações médias |
| Contador nível 3 | Operações maiores e múltiplos CNPJs/ativos |
| Escritório de contabilidade | Operações grandes, complexas e com muitos ativos |

Custos e exigências valem tanto para operação normal quanto para prisão/gestão assistida.

## 20.5 Outros profissionais

- Advogado
- Auditor
- Gerente
- Diretor executivo
- Consultor patrimonial
- Gestor de investimentos
- Gestor social/reputacional
- Especialista em leilões
- Especialista em crédito
- Especialista tributário

## 20.6 Dicas e oportunidades geradas por profissionais

A partir de certo nível, profissionais contratados podem gerar dicas:

- compra de imóvel;
- desconto de imposto;
- oportunidade de investimento;
- regularização pendente;
- projeto social;
- terreno em leilão;
- ativo subvalorizado;
- imóvel de baixa rentabilidade;
- realocação patrimonial.

Profissionais melhores devem oferecer dicas:

- mais úteis;
- mais frequentes;
- mais precisas;
- com melhor análise de risco.

## 20.7 Consultor patrimonial avançado

Consultores de nível alto podem sugerir realocação patrimonial avançada.

Exemplo de recomendação:

- vender imóvel A com baixa rentabilidade;
- comprar imóvel B com maior potencial;
- comparar rentabilidade, risco, localização, valorização e demanda;
- apresentar justificativa clara.

---

# 21. Módulo 17 — Filantropia, Instituições Sociais e Títulos

## 21.1 Responsabilidade

Controlar instituições sociais, doações, manutenção, títulos, reputação social, benefícios fiscais e prestígio.

## 21.2 Instituições sociais

Jogador pode construir, manter ou doar para instituições de ajuda social.

Exemplos:

- caridade;
- centro de idosos;
- apoio a pessoas com câncer;
- instituições de assistência;
- projetos comunitários;
- escolas sociais;
- centros de capacitação;
- hospitais/apoio médico social;
- abrigos;
- centros de alimentação.

## 21.3 Benefícios fiscais e sociais

Investir em instituições sociais pode gerar:

- descontos em impostos;
- melhora de reputação;
- títulos;
- prioridade em certas disputas;
- melhor tratamento institucional;
- convites;
- notícias positivas;
- melhoria da relação com NPCs;
- redução de hostilidade institucional.

## 21.4 Títulos sociais aprovados

Trilha de títulos:

1. Benfeitor Local
2. Amigo da Comunidade
3. Cidadão da Cidade
4. Cidadão do Ano
5. Chave da Cidade
6. Comendador Estadual
7. Honra Nacional
8. Patrono do Desenvolvimento

## 21.5 Efeitos práticos dos títulos

Títulos devem gerar efeitos reais, como:

- impacto em impostos;
- preferência/prioridade em compra de imóveis ou terrenos em disputa;
- acesso a oportunidades institucionais;
- avisos especiais de leilões melhores;
- redução gradual de multa em casos leves;
- melhores condições de acordo;
- menor severidade em certas penalidades;
- benefícios processuais moderados;
- melhora de reputação pública.

## 21.6 Módulos separados dentro da área social

A trilha social deve ser modularizada em:

1. Módulo de títulos
2. Módulo de construção de instituições sociais
3. Catálogo de instituições sociais
4. Módulo de ganho/perda de reputação
5. Módulo de manutenção das instituições
6. Módulo de notificações sociais

## 21.7 Perda de títulos e reputação

O jogador pode perder reputação ou título se:

- deixar instituição abandonada;
- atrasar manutenção;
- cometer infrações graves;
- sujar reputação;
- descumprir requisitos;
- manipular doações;
- negligenciar obrigações sociais.

Notificações devem avisar:

- manutenção atrasada;
- risco de perda de título;
- perda de requisito;
- mudança de status;
- necessidade de regularização.

## 21.8 Gestor social/reputacional

Em níveis altos, o jogador pode contratar gestor social/reputacional.

Funções:

- organizar eventos;
- responder convites;
- comparecer em nome do jogador em alguns compromissos;
- reduzir sobrecarga;
- acompanhar requisitos de títulos;
- alertar riscos reputacionais.

O jogador sempre deve poder participar pessoalmente quando quiser.

---

# 22. Módulo 18 — Reputação e Relacionamentos

## 22.1 Responsabilidade

Controlar reputação geral, reputação institucional, reputação social, reputação com NPCs e reputação regional.

## 22.2 Tipos de reputação

| Tipo | Afeta |
|---|---|
| Reputação institucional | Império, fiscalização, concessões, acordos, penalidades |
| Reputação social | títulos, instituições, eventos, filantropia |
| Reputação empresarial | crédito, parceiros, investidores, papéis |
| Reputação com NPCs | rivalidade, parceria, provocações, cooperação |
| Reputação regional | valor dos imóveis, ocupação, fluxo, atratividade |

## 22.3 Crescimento patrimonial sem reputação

Jogadores sem títulos, que crescem muito patrimônio, atrasam pagamentos, ignoram obrigações ou não fazem contribuições sociais devem sofrer:

- fiscalização mais intensa;
- maior risco de multas;
- punições mais severas;
- menor tolerância institucional;
- menos convites e oportunidades.

## 22.4 Capital institucional

Ao investir em contribuição social, instituições, reputação e títulos, o jogador:

- reduz peso institucional;
- normaliza relação com o Império;
- recebe tratamento regulatório mais equilibrado;
- tem acesso a oportunidades melhores;
- melhora sua imagem perante NPCs e população.

## 22.5 Estado implementado atual

O código atual já possui reputação funcional parcial em `Participant`.

Reputações ativas:

- `institutional`;
- `social`;
- `business`.

Efeitos já aplicados:

- reputação institucional abaixo de -40 bloqueia concessões;
- recuperação institucional pode remover bloqueio de concessões quando o estado legal permite;
- reputação empresarial abaixo de -60 bloqueia crédito;
- recuperação empresarial pode remover bloqueio de crédito quando o estado legal permite;
- governança mensal reduz reputação institucional por atraso e concede bônus por mês limpo;
- banco usa reputação empresarial no score de crédito;
- concessões e alguns requisitos territoriais consultam reputação institucional.

Reputação regional, histórico detalhado, relação reputacional profunda com NPCs/Império, títulos e filantropia ainda são planejamento.

---

# 23. Módulo 20 — Gazeta Patrimonial

Observação de numeração: a taxonomia oficial vigente em `11_modulos/MODULOS_OFICIAIS_IP.md` e `11_modulos/ARVORE_DE_MODULOS.md` define a Gazeta Patrimonial como **Módulo 20 — Jornal / Gazeta Patrimonial**. O número 23 deste título é apenas a seção interna deste Documento Mestre.

## 23.1 Responsabilidade

Controlar notícias, reportagens, entrevistas, comunicados e narrativa pública do mundo do jogo.

## 23.2 Submódulos

### Notícias

Informativos objetivos sobre:

- eventos da cidade;
- leilões;
- economia;
- avisos públicos;
- mudanças regionais;
- concessões;
- inaugurações;
- falências;
- alertas.

### Reportagens

Matérias mais narrativas e destacadas sobre:

- prisão;
- conquista de títulos;
- rivalidades;
- falência de NPC;
- inauguração de grandes obras;
- eventos especiais;
- disputas de leilões;
- parcerias empresariais;
- projetos sociais;
- escândalos.

## 23.3 Entrevistas e falas públicas

NPCs podem usar entrevistas para:

- provocar jogador;
- comemorar vitórias;
- agradecer parceiros;
- atacar rivais;
- comentar mercado;
- reforçar personalidade.

Jogador também pode aparecer em notícias conforme feitos relevantes.

## 23.4 Integrações

A Gazeta deve receber eventos de:

- leilões;
- NPCs;
- títulos;
- governança;
- prisões;
- falências;
- obras;
- turismo;
- concessões;
- investimentos;
- filantropia.

---

# 24. Módulo 21 — Notificações, Eventos e Alertas

Observação de numeração: a taxonomia oficial vigente define Notificações, Eventos e Alertas como **Módulo 21**.

## 24.1 Responsabilidade

Controlar avisos ao jogador sobre obrigações, oportunidades, riscos, notícias, convites e mudanças de estado.

## 24.2 Tipos de notificação

- imposto vencendo;
- dívida vencendo;
- multa;
- fiscalização;
- manutenção atrasada;
- risco de perda de título;
- leilão aberto;
- disputa privada;
- oportunidade de compra;
- dica de profissional;
- baixa ocupação;
- demanda reprimida;
- concessão vencendo;
- processo aberto;
- risco de falência;
- evento social;
- reportagem publicada;
- mudança de vocação regional.

## 24.3 Notificações críticas

Notificações críticas ignoradas devem alimentar o módulo de penalidades.

Exemplo:

- 3 notificações graves ignoradas podem levar à prisão de 3 anos.

## 24.4 Classificação sugerida

| Nível | Exemplo | Consequência |
|---|---|---|
| Informativa | notícia, evento comum | sem punição |
| Operacional | manutenção, imposto, dívida | custo/multa se ignorar |
| Estratégica | oportunidade de leilão, dica de consultor | perda de oportunidade |
| Crítica | fiscalização, processo, notificação grave | penalidade, prisão, restrição |

---

# 25. Módulo 21 — Precificação, Avaliação e Negociação

## 25.1 Responsabilidade

Controlar cálculo de valor justo, preço pedido, aluguel, lucro, depreciação, valorização, propostas e negociação.

## 25.2 Regra base para ativos que geram lucro

Regra inicial sugerida:

> Valor de venda base = lucro anual líquido × 5

Ou seja, o valor de venda pode representar aproximadamente o lucro acumulado de 5 anos.

## 25.3 Casas e imóveis residenciais simples

Aluguel mensal pode ser calculado como cerca de:

> 1% do custo de construção ou aquisição do ativo por mês como aluguel-caixa

O preço final cobrado do inquilino residencial soma esse aluguel-caixa com utilidades e IPTU. No ciclo mensal, utilidades e IPTU continuam aparecendo como contas pendentes do proprietário, então o ganho efetivo após pagamento das contas é o valor da fórmula de 1%. Utilidades + IPTU do ativo não podem ultrapassar 55% do aluguel-caixa líquido em residenciais. Em comércios, hotéis, pousadas e negócios até nível 3, não há aluguel residencial: utilidades + IPTU formam custo fixo mensal equivalente a 70% da base líquida de 1%, ajustada por demanda/sazonalidade quando aplicável.

## 25.4 Hotéis, condomínios e prédios com várias unidades

Devem usar base diferente, considerando:

- quantidade de unidades;
- ocupação;
- diária ou aluguel médio;
- custos;
- vacância;
- sazonalidade;
- lucro operacional líquido;
- localização;
- classe regional;
- gestão.

## 25.5 Preço pedido por NPCs

NPCs podem pedir:

- 10% acima do valor justo;
- 20% acima do valor justo;
- valores ainda mais altos em ativos estratégicos.

Isso ensina avaliação patrimonial e negociação.

## 25.6 Oferta abaixo

Jogador pode oferecer abaixo do preço pedido.

Exemplo:

- NPC pede 20% acima do valor justo;
- jogador oferece 30% abaixo do pedido;
- negociação tenta fechar próximo ou abaixo do valor real;
- outros NPCs podem cobrir oferta.

## 25.7 Profissionais de avaliação

Consultores devem avisar:

- “Imóvel está 10% acima do valor real.”
- “Preço pedido está 20% acima do valor justo.”
- “Ativo está subvalorizado em 15%.”
- “Risco de queda regional reduz atratividade.”

## 25.8 Depreciação e desconto

Devem considerar:

- queda populacional;
- perda de reputação regional;
- má gestão;
- queda de lucratividade;
- degradação;
- redução de qualidade da região;
- vacância;
- abandono;
- custo de recuperação.

---

# 26. Módulo 22 — Interface, Gráficos e Manual do Jogador

## 26.1 Responsabilidade

Controlar visualização de dados, menus, gráficos, painéis, orientações, tooltips e manual progressivo.

## 26.2 Princípio

O jogo deve ensinar o jogador pela observação da economia, não por um manual gigante e cansativo.

Manual:

- ensina o básico;
- explica regras essenciais;
- apresenta conceitos iniciais;
- evita excesso de texto.

Gráficos e painéis:

- ajudam o jogador a aprender padrões;
- mostram setores econômicos;
- revelam oportunidades;
- tornam o sistema compreensível.

## 26.3 Gráficos desejados

- População por região
- Ocupação residencial
- Ocupação hoteleira
- Demanda reprimida turística
- Valor médio dos imóveis
- Renda por tipo de ativo
- Custos de utilidades
- Fluxo turístico
- Desempenho de papéis
- Dividendos
- Setores econômicos
- Reputação
- Dívidas e obrigações
- Leilões ativos

## 26.4 Arquitetura de UI Implementada (22A.1.13 — Cockpit)

A interface foi reestruturada em módulos independentes com um controlador central.

### Componentes-base

| Componente | Tipo | Descrição |
|---|---|---|
| **UIManager** | `Node` (autoload) | Controlador central da UI. Gerencia painéis, modais e toasts via API pública. |
| **PanelRegistry** | `RefCounted` | Catálogo de 12 painéis: id, título, dock, cena. Fonte única de verdade. |
| **PanelState** | `RefCounted` | Estado individual de painel aberto (nó, contexto, visibilidade). |
| **DockManager** | `RefCounted` | Gerencia qual painel está ativo em cada dock (left/right). |

### Painéis no RightDock

| Painel | Descrição |
|--------|-----------|
| **DashboardPanel** | Cards em grade com indicador, alerta e ação sugerida |
| **LotInfoPanel** | Blocos de Identificação, Situação, Vocação e Ações |
| **BillsPanel** | Contas pendentes com pagamento |
| **FinancialStatementPanel** | Extrato financeiro com filtros |
| **PortfolioPanel** | Carteira de papéis/ações e dividendos |
| **VentureReturnsPanel** | Empreendimentos: bruto, custos, líquido |
| **RegionalInfoPanel** | Dados regionais com cabeçalho fixo |
| **GazetaPanel** | Jornal/notícias |
| **NPCPanel** | Oponentes |
| **AuctionsPanel** | Leilões ativos |
| **AuctionDetailDialog** | Popup central para leilão de lote/imóvel/concessão |

### Componentes de Layout

| Componente | Hierarquia | Descrição |
|---|---|---|
| **TopBar** | ColorRect | Barra superior: caixa, patrimônio, renda, ativos, data completa e comando `Avancar Dia` (compacto com ícones) |
| **LeftDock** | PanelContainer | Gaveta recolhível com `DashboardPanel` fixo: cards de Resumo com ação sugerida |
| **RightDock** | PanelContainer | Gaveta recolhível de navegação e conteúdo; abre lote automaticamente se recolhido |
| **BottomStatusBar** | ColorRect | Barra inferior: estado legal, alertas, NPCs, resumo do dia |
| **ToastLayer** | CanvasLayer (layer=10) | Camada de notificações toast com pooling (máx. 4 simultâneos) |
| **ModalLayer** | CanvasLayer (layer=20) | Camada de modais com overlay escuro + container central |

### Arquitetura de Autoloads (ordem atual)

```ini
[autoload]
GameState="*res://autoload/game_state.gd"
EventBus="*res://scripts/core/event_bus.gd"
Gazeta="*res://scripts/gazeta/gazeta.gd"
Persistence="*res://scripts/core/persistence.gd"
NotificationManager="*res://scripts/ui/notification_manager.gd"
UIManager="*res://scripts/ui/core/ui_manager.gd"
```

### Regra Arquitetural — class_name vs Autoload

No Godot 4, autoloads são carregados antes dos scripts com `class_name`.
Para evitar erros de parse, scripts `RefCounted` que têm dependências não usam `class_name`.
Usa-se `preload` explícito com duck typing:

```gdscript
const _PanelRegistryScript = preload("res://scripts/ui/core/panel_registry.gd")
const _PanelStateScript = preload("res://scripts/ui/core/panel_state.gd")
const _DockManagerScript = preload("res://scripts/ui/core/dock_manager.gd")
```

### Estrutura de Cena

```
Main (Node3D)
├── UI (CanvasLayer, layer=0) ← camada reservada, sem UI legada instanciada
├── NewUI (CanvasLayer, layer=5) ← UI nova
│   ├── TopBar
│   ├── LeftDock
│   ├── RightDock
│   └── BottomStatusBar
├── ToastLayer (CanvasLayer, layer=10)
└── ModalLayer (CanvasLayer, layer=20)
```

### Estado de visibilidade das camadas

| Camada | Visibilidade | Responsabilidade |
|--------|-------------|------------------|
| UI (layer=0) | Vazia/reservada | `MainHUD`, `PanelManager` e `PanelTab` foram removidos; `main.gd` não instancia painéis legados |
| Painéis registrados | ⚡ dinâmicos | Instanciados sob demanda via `PanelRegistry` e `UIManager` |
| NewUI (layer=5) | ✅ TopBar | Dados principais, data completa e avanço manual de dia |
| NewUI (layer=5) | ✅ LeftDock | Gaveta recolhível com Dashboard Patrimonial e Resumo |
| NewUI (layer=5) | ✅ RightDock | Gaveta recolhível de navegação e conteúdo para Lote, Extrato, Contas e demais painéis |
| NewUI (layer=5) | ✅ BottomStatusBar | Estado legal, alertas, NPCs, resumo |
| ToastLayer (layer=10) | ✅ Ativo | Notificações temporárias (máx. 4) |
| ModalLayer (layer=20) | ⏸️ Overlay invisível | Só aparece ao abrir modal |

### Estilo visual (mockup)

Os componentes da NewUI seguem a paleta do mockup HTML (`ip_ui_mockup.html (1).html`):

- **Paleta**: fundo `#0D0D0F`, ouro `#C9A84C`, pergaminho claro `#EDE6D6`, pergaminho escuro `#C4B896`, muted `#9A9080`
- **Docks**: `StyleBoxFlat` com borda dourada sutil `border_color = #7A622A`, background `Color(0.051, 0.051, 0.059, 0.55)`
- **Abas**: texto inativo `#9A9080`, ativo `#C9A84C` (gold), hover `#EDE6D6`, `font_size=10`
- **TopBar**: texto `#EDE6D6` com `font_size=14`, fundo `Color(0.086, 0.086, 0.102, 0.96)`, botão dourado `Avancar Dia`
- **BottomStatusBar**: texto `#C4B896` com `font_size=12`, fundo `Color(0.086, 0.086, 0.102, 0.95)`

### Fluxo de clique no lote (22A.1.11)

```
Map.lot_selected signal
  → main.gd._on_lot_selected(lot)
    1. UIManager.open_lot_panel(lot)
    2. PanelRegistry["lot_info"] instancia LotInfoPanel
    3. RightDock.show_panel("lot_info", panel_instance)
    4. LotInfoPanel.show_lot(lot)
```

### Integração atual (UIManager ↔ Docks)

- O `UIManager._add_panel_to_dock()` usa a API oficial dos docks (`show_panel`) quando disponível.
- `open_left_panel()` e `open_right_panel()` instanciam a cena registrada no `PanelRegistry`, criam `PanelState` e entregam o nó ao dock correto.
- `open_lot_panel()` substitui a ponte antiga: o `LotInfoPanel` nasce pelo registro oficial e recebe o lote selecionado por contexto.
- A regra arquitetural "Painel não abre outro painel" está implementada no `UIManager`.
- `test_ui_manager_22a.gd` cobre registro de cenas, abertura pelos docks, lote selecionado e ausência de `MainHUD`/`PanelManager` no runtime principal.
- `test_full_screen_functions.gd` valida que `MainHUD.tscn`, `main_hud.gd`, `panel_manager.gd`, `panel_tab.gd` e cenas temporárias de layout permanecem removidos do projeto ativo.

A UI nova gerencia a abertura de painéis via `UIManager.open_left_panel()` e `UIManager.open_right_panel()`.

---

# 27. Módulo 23 — Finais, Vitória e Game Over

## 27.1 Responsabilidade

Controlar objetivos finais, perfis de vitória, game over e equilíbrio entre caminhos.

## 27.2 Estilos de jogador

O jogo deve permitir múltiplos estilos:

- mestre dos investimentos;
- empreendedor imobiliário;
- filantropo;
- empresário duvidoso que vive com problemas legais;
- jogador irresponsável que paga atrasado;
- gestor institucional organizado;
- platinador completo.

## 27.3 Finais por perfil

### Mestre Imobiliário

Vence acumulando patrimônio e renda altíssimos com imóveis.

### Mestre Investidor Sênior

Vence acumulando patrimônio e renda altíssima com dividendos/investimentos.

### Patrono Social

Vence acumulando todos os títulos sociais e construções sociais relevantes.

### Imperador IP / Platinador

Vence ao conquistar todos os títulos, prédios, instituições, renda e patrimônio altíssimos em investimentos, imóveis e negócios.

## 27.4 Balanceamento dos finais

- Finais especializados devem ter dificuldade, tempo de jogo e complexidade relativamente equivalentes.
- Nenhum caminho especializado deve ser muito mais fácil ou muito mais rápido.
- O final supremo/platinador deve exigir mais tempo, maior complexidade e domínio de vários sistemas.

## 27.5 Game Over

Possíveis causas:

- falência completa;
- prisão prolongada com colapso patrimonial;
- reincidência grave;
- perda total de ativos estratégicos;
- incapacidade de pagar obrigações essenciais;
- cassação crítica de concessões;
- abandono total de empresas sem profissionais;
- penalidade institucional máxima.

---

# 28. Multiplayer Futuro

## 28.1 Decisão atual

Prioridade inicial:

- 1 jogador com NPCs.

Modo futuro:

- 2 jogadores com NPCs;
- idealmente cada jogador em sua própria tela/dispositivo;
- posteriormente até 4 jogadores com 12 NPCs, totalizando até 16 participantes.

## 28.2 Implicação de arquitetura

Mesmo no single-player, a arquitetura deve evitar acoplamento excessivo ao “jogador único”. Jogador e NPCs devem ser tratados como participantes com regras semelhantes.

Isso facilitará multiplayer no futuro.

---

# 29. MVP Jogável Recomendado

## 29.1 Objetivo do MVP

Criar uma versão mínima jogável que prove o ciclo central:

> comprar terreno → construir ativo → atrair população/demanda → gerar renda → pagar custos/impostos → competir em leilões → evoluir patrimônio → enfrentar regras institucionais básicas.

## 29.2 Escopo mínimo

### Sistemas essenciais do MVP

1. Mapa pequeno com regiões e UPT
2. Terrenos públicos do Império
3. Leilão público simples
4. Compra de terreno
5. Construção residencial simples
6. Construção comercial simples
7. População e demanda básica
8. Receita e custos mensais
9. Impostos simples
10. Notificações básicas
11. NPCs simples competindo em leilões
12. Níveis iniciais do jogador
13. Banco/crédito básico
14. Profissional básico: contador nível 1 ou gerente simples
15. Governança básica com multas/notificações
16. Gazeta simples com notícias automáticas

## 29.3 Ativos mínimos do MVP

- Terreno vazio
- Casa simples
- Pequeno comércio
- Prédio residencial pequeno
- Hotel simples apenas se o MVP incluir área turística
- Instituição social simples opcional

## 29.4 Fora do MVP inicial

Deixar para fases posteriores:

- papéis/ações complexas;
- múltiplos bancos avançados;
- concessões completas;
- prisão detalhada;
- turismo sazonal profundo;
- multiplayer;
- todos os títulos sociais;
- grandes empresas nível 5;
- manipulação societária;
- jornal narrativo avançado;
- mapa completo com 11.000 UPT.

---

# 30. Ordem Recomendada de Implementação

## Fase 0 — Documentação e modelagem

1. Documento mestre
2. Árvore final de módulos
3. Glossário
4. Entidades de dados
5. Eventos entre módulos
6. Regras do MVP
7. Tabelas iniciais de balanceamento

## Fase 1 — Núcleo técnico

1. Calendário/tempo
2. Participantes: jogador e NPC
3. Caixa, renda, patrimônio
4. Sistema de eventos
5. Salvamento/carregamento

## Fase 2 — Mapa e UPT

1. Mapa pequeno
2. Regiões
3. Terrenos
4. UPT por terreno/construção
5. Área desbloqueada
6. Visual básico dos estados

## Fase 3 — Terrenos, construção e renda

1. Comprar terreno
2. Construir casa/comércio
3. Obra em andamento
4. Ativo concluído
5. Receita mensal
6. Custos mensais
7. Manutenção básica

## Fase 4 — População e demanda

1. População por região
2. Ocupação residencial
3. Demanda comercial
4. Renda variável por demanda
5. Valorização/desvalorização regional simples

## Fase 5 — Leilões e NPCs

1. Leilão público básico
2. Lances de NPC
3. Limite de leilões por nível
4. Ativos privados à venda
5. Disputa privada simples

## Fase 6 — Obrigações e governança básica

1. Impostos
2. Dívidas
3. Notificações
4. Multas simples
5. Reputação inicial
6. Consequência por ignorar aviso

## Fase 7 — Banco e crédito básico

1. Banco IP Patrimônio
2. Empréstimo simples
3. Financiamento imobiliário básico
4. Garantia simples
5. Capacidade de pagamento

## Fase 8 — Profissionais básicos

1. Contador nível 1
2. Gerente simples
3. Advogado básico
4. Custos mensais
5. Redução de risco operacional

## Fase 9 — Jornal e eventos narrativos

1. Gazeta simples
2. Notícia de leilão
3. Notícia de construção
4. Notícia de falência
5. Notícia de título ou multa

## Fase 10 — Expansão pós-MVP

1. Turismo sazonal
2. Hotéis por estrelas
3. Serviços essenciais
4. Concessões
5. Banco Imperial
6. Papéis/ações
7. Títulos sociais completos
8. Prisão e gestão assistida completa
9. NPCs avançados
10. Mapa grande

---

# 31. Entidades de Dados Sugeridas

## 31.1 Participant

Representa jogador ou NPC.

Campos principais:

- id
- nome
- tipo: jogador/NPC
- perfil
- caixa
- renda_mensal_liquida
- patrimonio_liquido
- nivel
- reputacao_institucional
- reputacao_social
- reputacao_empresarial
- titulos
- profissionais
- ativos
- dividas
- papeis
- leiloes_ativos_compra
- leiloes_ativos_venda
- estado_legal

## 31.2 Region

Representa região/bairro.

Campos:

- id
- nome
- UPT_total
- UPT_ocupada
- populacao
- capacidade_residencial
- vocacao_atual
- classe_turistica
- classe_comercial
- classe_logistica
- infraestrutura
- reputacao_regional
- fluxo
- demanda_comercial
- demanda_turistica
- valorizacao

## 31.3 LandPlot

Representa terreno.

Campos:

- id
- regiao_id
- proprietario_id
- estado: publico/privado/em_leilao/bloqueado
- UPT
- classe_localizacao
- vocacao_recomendada
- valor_justo
- preco_pedido
- construcoes_possiveis

## 31.4 BuildingAsset

Representa construção/imóvel/negócio físico.

Campos:

- id
- terreno_id
- proprietario_id
- tipo
- nivel
- estado_visual
- UPT_ocupada
- valor_justo
- preco_pedido
- receita_mensal
- custo_mensal
- lucro_liquido
- ocupacao
- manutencao
- utilidades
- profissionais_exigidos
- risco_falencia

## 31.5 Auction

Representa leilão.

Campos:

- id
- tipo
- ativo_id
- vendedor_id
- participantes
- lance_inicial
- lance_atual
- vencedor_atual
- prazo
- status
- exige_reputacao_limpa
- origem: publico/privado/forcado/concessao

## 31.6 Professional

Representa profissional contratado.

Campos:

- id
- tipo
- nivel
- custo_mensal
- capacidade
- reduz_risco
- desbloqueia_limite
- gera_dicas
- area_de_atuacao

## 31.7 InvestmentPaper

Representa papel/ação.

Campos:

- id
- empresa_id
- preco_atual
- dividend_yield
- volatilidade
- quantidade_emitida
- quantidade_disponivel
- controlador_id
- desempenho_empresa
- risco
- status

## 31.8 GovernanceCase

Representa processo/notificação/fiscalização.

Campos:

- id
- participante_id
- tipo
- gravidade
- notificacoes_emitidas
- prazo
- status
- multa
- risco_prisao
- reincidencia
- orgao_responsavel

## 31.9 NewsItem

Representa notícia/reportagem.

Campos:

- id
- tipo: noticia/reportagem/entrevista/comunicado
- titulo
- texto
- data
- envolvidos
- importancia
- modulo_origem
- visivel_na_gazeta

## 31.10 Notification

Representa alerta ao jogador.

Campos:

- id
- participante_id
- tipo
- gravidade
- titulo
- texto
- prazo
- acao_recomendada
- modulo_origem
- status
- pode_gerar_penalidade

---

# 32. Dependências Entre Módulos

| Módulo | Depende de | Alimenta |
|---|---|---|
| Mapa/UPT | Núcleo | Construções, população, leilões |
| Construções | Mapa, participantes | População, renda, utilidades, leilões |
| População | Construções, regiões | Demanda, negócios, turismo, utilidades |
| Negócios | População, região, utilidades | Renda, papéis, emprego, notícias |
| Turismo | Região, hotéis, transporte | Hotéis, comércio, papéis, utilidades |
| Utilidades | Construções, população, negócios | Custos, concessões, dividendos |
| Bancos/crédito | Participantes, ativos | Dívidas, leilões, construção |
| Investimentos | Negócios, concessões | Dividendos, patrimônio, governança |
| Leilões | Ativos, participantes | Mercado, NPCs, notícias, governança |
| NPCs | Todos os sistemas principais | Competição, notícias, leilões |
| Governança | Participantes, obrigações | Penalidades, notificações, reputação |
| Penalidades | Governança, notificações | Prisão, falência, restrições |
| Profissionais | Participantes, negócios | Redução de risco, dicas, limites |
| Filantropia/títulos | Participantes, instituições | Reputação, impostos, oportunidades |
| Gazeta | Eventos de todos os módulos | Narrativa, feedback ao jogador |
| Notificações | Todos os módulos | Ações do jogador, penalidades |

---

# 33. Regras Não Negociáveis Consolidadas

1. O termo oficial é **UPT**.
2. O jogo deve ser modular.
3. NPCs e jogador devem seguir as mesmas regras-base.
4. Sistema de Governança Patrimonial deve ser físico no mapa.
5. Terrenos públicos começam pertencendo ao Império.
6. Terrenos públicos só entram por leilão público.
7. Ativos privados podem ser negociados diretamente ou por disputa privada.
8. Leilões institucionais/concessões exigem reputação limpa.
9. Concessões de serviços essenciais são raras, caras e temporárias.
10. Todo prédio/negócio/casa paga utilidades.
11. Profissionais são obrigatórios conforme complexidade.
12. Contador não é obrigatório para negócios pequenos nível 1.
13. A partir de negócios nível 2, contador passa a ser obrigatório.
14. Prisão limita ações do jogador, mas não paralisa totalmente o jogo.
15. Sem profissionais, empresas podem falir durante prisão/restrição.
16. Títulos sociais têm efeitos práticos.
17. Reputação melhora ou piora relação com o Império.
18. Crescer patrimônio sem organização aumenta fiscalização.
19. Papéis/ações devem refletir desempenho real das empresas.
20. Má gestão proposital para manipular papéis gera risco institucional.
21. Hotéis dependem fortemente de localização turística.
22. Turismo tem sazonalidade anual.
23. Cidade pode mudar de vocação positiva ou negativamente.
24. O jogo deve ter múltiplos finais equilibrados.
25. Prioridade inicial é single-player com NPCs.

---

# 34. Decisões em Aberto para Calibração Futura

Estas decisões ainda podem ser definidas durante implementação ou balanceamento:

1. Valores exatos dos níveis de patrimônio líquido.
2. Tabela completa de custos por construção.
3. Tabela de UPT por tipo de construção.
4. Quantidade exata de terrenos por região.
5. Fórmula final de valorização imobiliária.
6. Fórmula final de ocupação residencial.
7. Fórmula final de demanda comercial.
8. Fórmula detalhada de dividendos.
9. Tabela completa de custos de utilidades.
10. Lista final de órgãos do Sistema de Governança Patrimonial.
11. Lista final de profissões e níveis.
12. Lista final de instituições sociais.
13. Requisitos exatos para cada título social.
14. Critérios exatos para finais de vitória.
15. Quantidade inicial de NPCs no MVP.
16. Balanceamento de dificuldade por perfil de NPC.
17. Lista final de regiões inspiradas em Natal/RN.
18. Regras visuais finais para cada estado do ativo.

---

# 35. Estrutura de Documentos Recomendados

Este documento mestre deve ser dividido depois em documentos menores para implementação.

## 35.1 Documentos de design

1. **GDD — Game Design Document**
   - visão geral;
   - público;
   - loop principal;
   - estilo de jogo;
   - sistemas centrais;
   - objetivos e finais.

2. **Documento de Arquitetura Modular**
   - módulos;
   - submódulos;
   - dependências;
   - eventos;
   - responsabilidades.

3. **Documento de Regras Econômicas**
   - renda;
   - custos;
   - impostos;
   - crédito;
   - juros;
   - valuation;
   - aluguel;
   - lucro.

4. **Documento de Mapa e UPT**
   - regiões;
   - UPT;
   - capacidade;
   - terrenos;
   - vocação regional;
   - desbloqueios.

5. **Documento de NPCs**
   - perfis;
   - personalidades;
   - estratégias;
   - falas;
   - eficiência;
   - evolução.

6. **Documento de Governança e Penalidades**
   - órgãos;
   - notificações;
   - multas;
   - prisão;
   - gestão assistida;
   - reincidência.

7. **Documento de Investimentos e Papéis**
   - empresas listadas;
   - dividendos;
   - volatilidade;
   - controle societário;
   - manipulação;
   - liquidação.

8. **Documento de Turismo e Hotelaria**
   - capacidade;
   - sazonalidade;
   - ocupação;
   - hotéis;
   - localização;
   - demanda reprimida.

9. **Documento de Filantropia e Títulos**
   - instituições;
   - doações;
   - manutenção;
   - títulos;
   - benefícios;
   - perda de reputação.

10. **Documento de MVP e Roadmap**
    - primeira versão jogável;
    - fases;
    - ordem de implementação;
    - escopo fora do MVP.

## 35.2 Documentos técnicos futuros

1. Especificação de dados
2. Diagrama de entidades
3. Diagrama de eventos
4. Tabelas CSV/JSON de balanceamento
5. Checklist de implementação por módulo
6. Plano de testes
7. Plano de salvamento/carregamento
8. Guia de UI/UX
9. Guia de conteúdo textual da Gazeta
10. Manual básico do jogador

---

# 36. Checklist de Próxima Etapa

## 36.1 Consolidar árvore final de módulos

Transformar a arquitetura em uma árvore definitiva:

- módulo;
- submódulo;
- regra;
- dados necessários;
- eventos gerados;
- módulos dependentes.

## 36.2 Criar planilhas/tabelas base

Tabelas iniciais necessárias:

- tipos de terreno;
- tipos de construção;
- UPT por construção;
- custo de construção;
- tempo de construção;
- receita base;
- custo base;
- consumo de utilidades;
- profissionais exigidos;
- níveis de jogador;
- títulos sociais;
- tipos de NPC;
- tipos de leilão;
- tipos de notificação.

## 36.3 Definir MVP tecnicamente

Para começar a implementação, o MVP deve ter escopo fechado por:

- mapa pequeno;
- número de regiões;
- quantidade de terrenos;
- tipos de construção;
- quantidade de NPCs;
- regras ativas;
- regras simuladas/simplificadas;
- telas mínimas.

## 36.4 Preparar implementação em Godot/Linux

Decisão contextual do projeto:

- desenvolvimento inicial em Linux/Ubuntu;
- preferência por Godot;
- exportação futura para Windows.

A arquitetura deve ser organizada para suportar dados em arquivos externos quando possível, facilitando ajustes de balanceamento sem reescrever lógica.

---

# 37. Resumo Executivo

O IP — Império Patrimonial deve ser construído como uma simulação modular de patrimônio, cidade e instituições. O jogador cresce comprando terrenos, construindo ativos, gerando renda, competindo com NPCs, investindo, contratando profissionais e lidando com regras reais de organização patrimonial.

O diferencial do projeto está em unir:

- simulação urbana;
- educação financeira;
- leilões e mercado patrimonial;
- NPCs competitivos;
- governança institucional;
- reputação social;
- filantropia;
- investimentos dinâmicos;
- turismo sazonal;
- cidade viva;
- múltiplos caminhos de vitória.

A documentação deve agora sair do nível de ideias e virar base de produção: árvore de módulos, tabelas de dados, MVP, ordem de implementação e regras testáveis.

O planejamento geral está maduro o suficiente para avançar para a fase de documentação técnica detalhada e, depois, implementação módulo por módulo.

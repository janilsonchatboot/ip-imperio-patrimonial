# Regras — Gazeta Patrimonial

Módulos relacionados: 1, 13, 14, 15, 18, 19, 20, 21 e 22.

## Numeração oficial

A Gazeta Patrimonial é o **Módulo 20 — Jornal / Gazeta Patrimonial**.

Fontes oficiais:

- `11_modulos/MODULOS_OFICIAIS_IP.md`
- `11_modulos/ARVORE_DE_MODULOS.md`
- `docs/modulos/gazeta.md`

O Documento Mestre usa a seção interna `23` para tratar da Gazeta. Quando aparecer `Módulo 19 — Gazeta Patrimonial` em trecho antigo, considerar erro de numeração: o módulo 19 oficial é Reputação.

## Regra central

A Gazeta Patrimonial é a camada narrativa pública do IP. Ela recebe eventos econômicos, urbanos, sociais, institucionais e competitivos e transforma esses eventos em notícias, reportagens, entrevistas e comunicados.

A Gazeta não é apenas decoração. Ela deve:

- dar vida à cidade;
- mostrar consequências das ações;
- expor rivalidades e parcerias;
- divulgar leilões e concessões;
- noticiar falências, títulos, multas e grandes obras;
- reforçar personalidade de NPCs;
- devolver feedback narrativo ao jogador.

## Tipos de publicação

| Tipo | Uso |
|---|---|
| Notícia | Registro curto e objetivo de evento relevante |
| Reportagem | Texto mais narrativo sobre evento importante |
| Entrevista | Fala pública de NPC, autoridade ou jogador |
| Comunicado | Aviso oficial, institucional ou operacional |

## Eventos que alimentam a Gazeta

- leilões públicos, privados, forçados e concessões;
- lances vencidos ou perdidos contra NPCs;
- compras importantes e grandes obras;
- falências de jogador, NPCs ou empresas;
- títulos sociais e projetos filantrópicos;
- multas, processos, prisões e escândalos;
- mudanças regionais, turismo e infraestrutura;
- investimentos, papéis e troca de controlador;
- rivalidades, parcerias e provocações públicas.

## Integração com eventos

A Gazeta deve ser alimentada pelo barramento de eventos do jogo. O núcleo e os demais módulos disparam eventos; a Gazeta decide se o evento vira notícia, reportagem, entrevista ou comunicado.

Cada publicação deve ter pelo menos:

- `id`;
- `type`;
- `title`;
- `body`;
- `date`;
- `participants`;
- `importance`;
- `source_module`;
- `visible`.

## MVP

No MVP, a Gazeta deve ser simples:

- notícias automáticas curtas;
- publicação por evento relevante;
- sem entrevistas complexas;
- sem texto longo;
- histórico básico consultável quando houver UI.

Eventos mínimos do MVP:

- leilão aberto;
- leilão vencido;
- construção concluída;
- falência;
- título social;
- multa ou penalidade importante.

## Situação atual no código

- `Gazeta` existe como autoload em `scripts/gazeta/gazeta.gd`.
- `Gazeta.news_items` mantém a fila de publicações.
- `Gazeta.publish_news()` cria `NewsItem` com os campos mínimos.
- A fila entra no snapshot/save-load em `GameState.gazeta.news_items`.
- Eventos já conectados: leilão público aberto, leilão de concessão aberto, leilão finalizado, compra direta de lote e construção concluída.
- Leilões comuns e expansão/liberação de lotes podem virar registro histórico, mas não devem disparar toast por padrão. Toast de leilão fica reservado para concessões de utilidades e empreendimentos de nível 5 ou superior.
- Compra/venda de ações pelo jogador não deve gerar toast transacional. A Bolsa Imperial só deve avisar quando novos papéis ficarem disponíveis ou quando houver sinal relevante de mercado.
- Notícias ainda não alteram estratégia de NPCs; memória estratégica e reação a manchetes ficam como evolução do Módulo 14. A memória relacional inicial dos NPCs já existe, mas é alimentada por eventos de relação, não por leitura automática da Gazeta.

Ainda faltam UI, notificações para publicações importantes, templates por evento, filtro de repetição e gatilhos de falência, títulos, multas, turismo, concessões, parceria e escândalos.

## Pós-MVP

Depois do MVP, a Gazeta evolui para jornal narrativo avançado:

- entrevistas por personalidade de NPC;
- provocações e respostas públicas;
- escândalos e reportagens especiais;
- cobertura turística e institucional;
- textos com variação para evitar repetição;
- impacto prático em reputação, NPCs, papéis, população e oportunidades.

## Regras de publicação

- Nem todo evento deve virar notícia; eventos repetitivos devem ser filtrados.
- Eventos de alta importância podem virar manchete ou reportagem.
- Eventos de média importância viram notícia.
- Eventos institucionais podem virar comunicado.
- Rivalidade forte pode adicionar fala pública de NPC.
- Parceria forte pode gerar notícia positiva ou entrevista colaborativa.
- Reputação baixa pode gerar tom crítico em reportagens institucionais.
- Títulos e filantropia podem gerar notícia positiva.

## Pendências de calibração

- frequência de publicação;
- escala numérica de importância;
- tom editorial da Gazeta;
- modelos de manchete por evento;
- falas por personalidade de NPC;
- regra contra repetição excessiva;
- UI: tela própria, painel lateral, pop-up ou aba;
- impacto prático de reportagens em reputação, mercado e NPCs.

# MVP — IP: Império Patrimonial

> Documento histórico. Não usar como guia ativo de implementação.
> Guias oficiais ativos: `PAINEL_IP.md`, `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` e `docs/status_modulos_implementacao.md`.

## Objetivo do MVP

Criar uma versão jogável mínima que prove o ciclo central do jogo.

## Loop principal inicial

1. Jogador compra terreno
2. Jogador constrói imóvel ou negócio simples
3. Ativo gera renda
4. Jogador paga custos e obrigações
5. Cidade/população reage
6. NPCs competem por oportunidades
7. Jogador expande patrimônio

## Estado real atual do MVP

Já existe no protótipo:

- mapa 3D 8x8 com lotes clicáveis;
- lote ligado a bairro, classe, vocação, zona, tipo de lote, UPT e preço regional;
- 3 lotes iniciais disponíveis e demais lotes bloqueados;
- compra direta de compatibilidade e leilão público imperial básico;
- obra em andamento por prazo e conclusão diária;
- renda, custo, patrimônio e extrato por participante;
- população/demanda regional inicial afetando comércio comum;
- catálogo inicial de ativos com porte, maturidade e risco;
- 12 NPCs iniciais como participantes;
- Antônio Valença como NPC patrimonialista de ciclo MVP;
- teste automatizado de 6 meses validando NPC entrar em leilão, vencer, construir e receber renda;
- Gazeta básica com eventos iniciais;
- save/load de jogador, NPCs, mapa, leilões e Gazeta;
- testes GUT e pytest.

## Sistemas mínimos do MVP

- Mapa simples
- Terrenos
- Compra de terreno
- Construção básica
- Renda mensal
- Custos mensais
- População simplificada
- NPC simples
- Leilão básico
- Notificações básicas
- Salvamento básico

## Próximos cortes do MVP

1. Criar sistema de notificações/alertas mínimo.
2. Exibir ações de NPC e leilões na UI/Gazeta de forma mais clara.
3. Adicionar governança básica: multa simples, obrigação vencida e bloqueio institucional inicial.
4. Adicionar profissional mínimo: contador/gerente simples com custo e bônus.
5. Evoluir leilão privado e leilão forçado depois do leilão público básico.

# Sprint 3 — Clareza do estado de envio e aviso único ao reconectar

> Fala do cliente: "Quando a internet volta, o app me avisa a mesma coisa várias vezes, e às vezes eu fico sem saber se uma tarefa foi mesmo enviada ou se ainda está parada."

## O que a investigação encontrou

| Pergunta | Achado |
|---|---|
| O que dispara o envio ao reconectar? | `syncPending()` era chamado por: cada evento do `connectivity_plus` (que emite `none` e depois a nova rede ao trocar wifi↔4G, ou wifi+vpn), abertura do app, volta do app do segundo plano, cada criação/edição/remoção e o timer de retry (5s, backoff até 5 min). `TaskSync.run()` já junta chamadas simultâneas, então não havia envio duplicado. |
| O que o usuário via? | O `SyncStatusBadge` existia e tinha teste, mas **nunca foi colocado na tela**. A lista de tarefas não mostrava estado nenhum. Era isso que gerava "fico sem saber se foi enviada". |
| Por que "várias vezes"? | Cada evento de rede era tratado como "voltou a conexão", sem distinguir queda real de troca de rede nem de evento repetido. Qualquer aviso ligado a esse evento sairia repetido. |

## User Story

**Como** pessoa que usa o app com internet instável,
**quero** ver se cada tarefa está guardada no aparelho, aguardando envio ou enviada, e receber um único aviso claro quando a conexão voltar,
**para** saber se minhas tarefas chegaram ao servidor sem receber o mesmo aviso repetido.

### Critérios de aceite

1. **Dado** que estou sem internet, **quando** crio ou altero uma tarefa, **então** ela aparece como "Guardada no aparelho".
2. **Dado** que estou com internet e a tarefa ainda não foi confirmada pelo servidor, **quando** olho a lista, **então** ela aparece como "Aguardando envio".
3. **Dado** que o servidor confirmou o envio, **quando** olho a lista, **então** ela aparece como "Enviada".
4. **Dado** que fiquei offline com tarefas pendentes, **quando** a conexão volta e o envio termina, **então** recebo um único aviso: quantas foram enviadas e, se sobrar, quantas ainda aguardam.
5. **Dado** que a rede oscila ou troca (wifi↔4G), **quando** a conexão se estabiliza, **então** não recebo aviso repetido, e tentativas automáticas de reenvio não geram aviso.
6. **Dado** que não havia nada pendente, **quando** a conexão volta, **então** nenhum aviso é mostrado.
7. **Dado** que há pendências ou falha de envio, **quando** estou na home, **então** vejo o indicador com a contagem e posso tocar para tentar de novo.

## Release — MoSCoW (MVP = o que resolve o pedido do cliente)

| Prioridade | Item | Justificativa |
|---|---|---|
| Must | Estado por tarefa (guardada / aguardando / enviada) na lista | Resolve diretamente "fico sem saber se foi enviada" |
| Must | Aviso único ao reconectar, com resultado real do envio | Resolve "avisa várias vezes" |
| Must | Filtrar oscilação de rede antes de considerar "voltou" | Sem isso o aviso único não é confiável |
| Must | Exibir o `SyncStatusBadge` já existente na home | Custo mínimo, já testado; mostra contagem e falha |
| Should | Padrão Adapter para a conectividade (item de reuso) | Torna a regra de reconexão testável; exigido pela entrega |
| Should | Textos em português e inglês | O app já é bilíngue |
| Could | Estado de envio também nos cards de progresso (carrossel) | Redundante com a lista para o MVP |
| Could | Botão "reenviar" por tarefa | O toque no indicador geral já reenvia tudo |
| Won't (agora) | Notificação push do sistema ao concluir envio | Exige permissão e trabalho em segundo plano; app aberto basta |
| Won't (agora) | Resolução de conflito mostrada ao usuário | Regra do `updatedAt` já resolve sem interação |

## Backlog do Sprint 3 e estimativas

As estimativas abaixo são **proposta inicial**. O Planning Poker (todos votam, cartas reveladas juntas) deve ser feito pela equipe; substituam esta coluna pelo resultado e registrem os votos.

| # | Item | Proposta (pontos) | Votos da equipe |
|---|---|---|---|
| 1 | `TaskSyncState` + chip na lista | 3 | _a preencher_ |
| 2 | `ReconnectTracker` / `ReconnectNotice` + aviso único | 5 | _a preencher_ |
| 3 | Adapter de conectividade com debounce | 3 | _a preencher_ |
| 4 | Ligar o badge na home + traduções | 2 | _a preencher_ |
| 5 | Testes, README, conferência N1/N2, vídeo | 3 | _a preencher_ |

**Sprint Goal:** quando a internet volta, a pessoa recebe um único aviso dizendo quantas tarefas foram enviadas e vê em cada tarefa se ela está guardada, aguardando ou enviada.

## Item de reuso — padrão Adapter

* **Problema real:** a lógica de conectividade estava inline no `HomeController`, presa à API do `connectivity_plus` (lista de conexões, `none` de passagem), sem teste possível.
* **Solução:** `ConnectivityMonitor` (porta, `Future<bool> isOnline` + `Stream<bool> onChanged`) e `ConnectivityPlusMonitor` (adapter) em `lib/data/network/connectivity_monitor.dart`. O controller passa a depender só de "online/offline".
* **Testes:** `test/connectivity_monitor_test.dart`.
* **Atenção, pendência da equipe:** o enunciado pede teste de regressão escrito *antes* de mexer. O comportamento antigo (qualquer conexão ≠ `none` dispara o envio) estava inline e sem teste, e foi coberto junto com a extração (`anyOnline`). Se a equipe quiser seguir a ordem à risca, o caminho é reverter a extração em um commit, escrever o teste contra o código antigo e reaplicar.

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

Os itens técnicos abaixo foram agrupados nas tarefas do backlog da equipe (planilha `backlog_sprint3.xlsx`), que foram estimadas no Planning Poker. Os votos de cada integrante estão no README.

| Tarefa | Itens técnicos | Pontos (Planning Poker) |
|---|---|---|
| T1 — Estado de envio de cada tarefa | 1. `TaskSyncState` + chip na lista; 4. badge na home + traduções | 5 |
| T2 — Aviso único ao reconectar | 2. `ReconnectTracker` / `ReconnectNotice` + aviso único; 3. Adapter de conectividade com debounce | 8 |
| T5 — Transversal | 5. Testes, README, conferência N1/N2, vídeo | 3 |

### Correção feita na revisão do código

O `TaskSyncChip` era montado dentro do `itemBuilder` do `ListView.builder`. Esses itens são construídos depois do `Obx` da lista, então mudanças em `pendingKeys` e `isOnline` não redesenhavam o chip (uma tarefa criada offline podia aparecer como "Enviada" até a lista mudar por outro motivo). Agora cada chip tem o próprio `Obx` (`LiveTaskSyncChip`), e o teste `chip na lista acompanha a fila de envio e a conexão` (`test/task_sync_state_test.dart`) protege esse comportamento.

**Sprint Goal:** quando a internet volta, a pessoa recebe um único aviso dizendo quantas tarefas foram enviadas e vê em cada tarefa se ela está guardada, aguardando ou enviada.

## Item de reuso — padrão Adapter

* **Problema real:** a lógica de conectividade estava inline no `HomeController`, presa à API do `connectivity_plus` (lista de conexões, `none` de passagem), sem teste possível.
* **Solução:** `ConnectivityMonitor` (porta, `Future<bool> isOnline` + `Stream<bool> onChanged`) e `ConnectivityPlusMonitor` (adapter) em `lib/data/network/connectivity_monitor.dart`. O controller passa a depender só de "online/offline".
* **Testes:** `test/connectivity_monitor_test.dart`.
* **Ordem dos testes:** o enunciado pede teste de regressão escrito *antes* de mexer. O comportamento antigo (qualquer conexão ≠ `none` dispara o envio) estava inline e sem teste, e foi coberto no mesmo commit da extração (`anyOnline`), não num commit anterior. O teste continua passando depois da mudança.

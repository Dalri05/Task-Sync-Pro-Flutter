// Testa as regras do Realtime Database (database.rules.json) contra o Firebase
// Emulator de verdade: contas criadas no Auth Emulator e leituras/gravações
// pela API REST do banco, com o token de cada usuário.
//
// Rodar: npx firebase-tools emulators:exec --project demo-tasksync --only auth,database "node --test test_firebase_rules/"
import { test, before } from 'node:test';
import assert from 'node:assert/strict';

const AUTH = 'http://127.0.0.1:9099';
const DB = 'http://127.0.0.1:9000';
const NS = 'demo-tasksync-default-rtdb';

async function signUp(email) {
  const res = await fetch(
    `${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-api-key`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password: 'senha-de-teste', returnSecureToken: true }),
    },
  );
  assert.equal(res.status, 200, await res.clone().text());
  const body = await res.json();
  return { uid: body.localId, token: body.idToken };
}

// status HTTP de uma leitura/gravação no caminho, com ou sem token
async function call(method, path, token, data) {
  const auth = token ? `&auth=${token}` : '';
  const res = await fetch(`${DB}/${path}.json?ns=${NS}${auth}`, {
    method,
    body: data === undefined ? undefined : JSON.stringify(data),
  });
  return res.status;
}

const task = { key: 't1', title: 'Estudar para a prova', show: 'yes', status: 'todo' };
let ana;
let bia;

before(async () => {
  ana = await signUp(`ana.${Date.now()}@example.com`);
  bia = await signUp(`bia.${Date.now()}@example.com`);
});

test('usuário grava e lê as próprias tarefas', async () => {
  assert.equal(await call('PUT', `Tasks/${ana.uid}/t1`, ana.token, task), 200);
  assert.equal(await call('GET', `Tasks/${ana.uid}`, ana.token), 200);
  assert.equal(await call('PATCH', `Tasks/${ana.uid}/t1`, ana.token, { show: 'no' }), 200);
});

test('usuário grava e lê o próprio perfil', async () => {
  assert.equal(await call('PATCH', `Users/${ana.uid}`, ana.token, { name: 'Ana' }), 200);
  assert.equal(await call('GET', `Users/${ana.uid}/name`, ana.token), 200);
});

test('usuário não lê nem grava tarefas de outra conta', async () => {
  assert.equal(await call('GET', `Tasks/${ana.uid}`, bia.token), 401);
  assert.equal(await call('PUT', `Tasks/${ana.uid}/t2`, bia.token, task), 401);
  assert.equal(await call('PATCH', `Users/${ana.uid}`, bia.token, { name: 'Bia' }), 401);
});

test('sem login não lê nem grava nada', async () => {
  assert.equal(await call('GET', `Tasks/${ana.uid}`), 401);
  assert.equal(await call('PUT', `Tasks/${ana.uid}/t3`, undefined, task), 401);
  assert.equal(await call('GET', 'Users'), 401);
});

test('ninguém lista todas as contas nem grava fora de Tasks/Users', async () => {
  assert.equal(await call('GET', 'Tasks', ana.token), 401);
  assert.equal(await call('GET', 'Users', ana.token), 401);
  assert.equal(await call('PUT', 'Outro/x', ana.token, { a: 1 }), 401);
});

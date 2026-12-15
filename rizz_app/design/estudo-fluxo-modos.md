# Estudo de fluxo — Conta única com modos Comprador / Vendedor

> Versão 1.1 · 06/12/2026 · Estado: **aplicada (Fases A–E)**
> Base: leitura de `app_router.dart`, `state/auth.dart`, `app_shell.dart`, `seller_shell.dart`, `splash_screen.dart`, `profile_screen.dart`, `wallet_screen.dart`, `seller_providers.dart` e `rizz_bottom_nav.dart`.

---

## 0. Resumo executivo

- **Uma conta por telefone.** A conta pode ter (ou não) uma loja. Ter loja é uma propriedade da conta, não um tipo de conta.
- **Dois modos de interface:** `comprador` e `vendedor`. O modo ativo decide qual shell abre por omissão, qual bottom nav aparece e qual é o destino do splash.
- **Troca de modo sem logout**, a partir do Perfil (comprador) e do avatar (vendedor).
- **Nada de redirecionamentos silenciosos entre modos.** Quando um link abre uma área do outro modo, mostramos um *gate* explícito com uma ação ("Mudar para comprador" / "Abrir modo vendedor"). Isto elimina a maior fonte de loops e de perda de contexto.
- **Carteiras separadas:** saldo do comprador (gastável) ≠ recebimentos da loja (levantamento). Nunca se misturam.
- **Auto-compra bloqueada** no checkout.
- **Migração compatível** do estado atual (`rizz.auth.v2`) para `rizz.auth.v3`.

Esforço estimado: **1 a 1,5 dias** de implementação + testes. Sem backend.

---

## 1. Princípios de UI/UX

1. **Uma identidade, dois contextos.** O utilizador nunca deve sentir que "mudou de conta". Deve sentir que mudou de *área*.
2. **O modo é sempre visível.** No vendedor já existe o eyebrow `VENDEDOR`; no comprador o cabeçalho é limpo. O seletor vive no Perfil/avatar, não na bottom nav (evita toques acidentais e não rouba um dos 5 lugares).
3. **Trocar de modo é uma ação deliberada.** Um toque + confirmação leve, nunca automático ao abrir um link.
4. **Nenhuma ação destrutiva ao trocar.** Carrinho, favoritos, endereços e rascunhos mantêm-se.
5. **Previsibilidade.** Ao entrar num modo, aterra-se sempre na raiz desse modo (`/` ou `/seller`), não num ecrã antigo.
6. **Estados vazios honestos.** Sem loja → onboarding. Loja em análise → estado de espera. Nunca um ecrã vendedor vazio e sem explicação.
7. **Dinheiro é sagrado.** O saldo de compras e o dinheiro da loja têm nomes, ecrãs e cores diferentes.

---

## 2. Modelo de domínio

```
Conta (telefone é a identidade)
├── nome, telefone
├── loja?  ──► Loja (storeId, nome, estado)
│              estado: none | pending | active | suspended
├── modoAtivo: comprador | vendedor
├── carteiraComprador (saldo gastável)
└── recebimentosLoja (somente leitura, levantamento)
```

### Invariantes

| # | Invariante |
|---|---|
| I1 | `modoAtivo == vendedor` só é válido se `loja.estado == active`. |
| I2 | `loja.estado == pending/suspended` → modo vendedor abre em estado de espera, nunca o painel. |
| I3 | Rotas transacionais do comprador exigem `modoAtivo == comprador`. |
| I4 | Rotas `/seller/*` exigem `loja.estado == active`. |
| I5 | `carteiraComprador` nunca é somada a `recebimentosLoja`. |
| I6 | Um artigo de `loja.storeId` não pode ser pago pela mesma conta. |
| I7 | Guest não tem loja e não entra em `/seller/*`. |
| I8 | Trocar de modo nunca apaga carrinho, favoritos, endereços ou encomendas. |

---

## 3. Máquina de estados

```
                    ┌──────────────┐
                    │   Guest      │  (só comprador)
                    └──────┬───────┘
                           │ login / registo
              ┌────────────▼────────────┐
              │ Conta sem loja          │
              │ modoAtivo = comprador   │
              └──────┬──────────┬───────┘
     "Vender no RIZZ"│          │
                     ▼          │
          ┌──────────────────┐  │
          │ Loja em análise  │  │  (pending)
          └────────┬─────────┘  │
                   │ aprovada    │
                   ▼            │
          ┌──────────────────┐  │
          │ Loja ativa       │◄─┘
          │ modo = comprador │
          └──────┬─────▲─────┘
     "Modo vendedor"│     │"Modo comprador"
                 ▼     │
          ┌──────────────────┐
          │ modo = vendedor  │
          └──────────────────┘
```

### Transições

| De | Ação | Para | Efeito |
|---|---|---|---|
| Guest | login | Comprador | `activeMode = comprador` |
| Guest | /seller | Login | gate com CTA |
| Comprador sem loja | "Vender no RIZZ" | Onboarding | cria loja `pending` |
| Comprador com loja | "Modo vendedor" | Vendedor | `go('/seller')` |
| Vendedor | "Modo comprador" | Comprador | `go('/')` |
| Vendedor | back no root | Comprador | `switchMode('comprador')` |
| Qualquer | logout | Guest | limpa sessão e modo |
| Vendedor | abrir `/cart` | Gate comprador | URL preservado |
| Comprador | abrir `/seller` | Gate vendedor | URL preservado |

---

## 4. Mapa de rotas e guardas

Legenda: **OK** = abre; **GATE-X** = ecrã explicativo com CTA para mudar de modo; **ONB** = onboarding de vendedor; **LOGIN** = login.

| Rota | Guest | Comprador | Vendedor | Sem loja |
|---|---|---|---|---|
| `/splash` `/login` `/signup` | OK | → home | → home | OK |
| `/` `/explore` `/favorites` `/cart` `/profile` | OK | OK | **GATE-B** | OK |
| `/product/:id` `/store/:id` | OK | OK | OK (pré-visualização) | OK |
| `/checkout` `/order-success` `/orders` `/wallet` `/addresses` `/coupons` | OK | OK | **GATE-B** | OK |
| `/notifications` `/settings` `/help` | OK | OK | OK (partilhadas) | OK |
| `/seller` `/seller/*` | **LOGIN** | **GATE-V** (se loja) | OK | **ONB** |

Notas:
- **GATE-B** e **GATE-V** são ecrãs, não `redirect`. Preservam a URL (importante para links partilhados) e não podem entrar em loop.
- `product` e `store` continuam a ser a exceção: o vendedor pode espreitar a montra pública sem mudar de modo (comportamento atual, que está certo).
- `/notifications`, `/settings` e `/help` passam a ser acessíveis nos dois modos. Hoje o vendedor não as alcança, o que é uma lacuna.

### Onde os gates vivem

- **GATE-B:** wrapper `BuyerOnly` nas rotas top-level transacionais + `AppShell` quando `activeMode == vendedor`.
- **GATE-V / ONB:** dentro do `SellerShell`, antes de montar o `navigationShell`.
- O `redirect` do GoRouter fica **mínimo**: só sessão/guest e rotas públicas. Deixa de forçar `/seller` e de expulsar o vendedor de `/`.

---

## 5. Fluxos detalhados

### F1 · Arranque
1. Splash (1,9 s) lê a sessão.
2. Sem sessão e sem guest → `/login`.
3. Guest → `/`.
4. Sessão → `activeMode == vendedor && loja ativa ? '/seller' : '/'`.
5. Se `activeMode == vendedor` mas a loja já não está ativa → corrige para `comprador`, persiste e abre `/`.

### F2 · Login
- Toggle `Cliente | Vendedor` mantém-se, mas **pré-seleção passa a Cliente**.
- Vendedor → sessão com `loja.storeId = 'kula'`, `activeMode = vendedor` → `/seller`.
- Cliente → `/`.
- O atalho demo e a password pré-preenchida ficam **fora** do fluxo de produção (podem ficar atrás de `kDebugMode`).

### F3 · Registo cliente
- Cria conta sem loja, `activeMode = comprador` → `/`.
- O Perfil mostra "Vender no RIZZ".

### F4 · Registo vendedor
- Cria conta + loja em `pending` (na demo, aprovada de imediato) → `/seller`.
- Se `pending`: ecrã "A loja está em análise" com prazo estimado e CTA "Explorar enquanto esperas" → modo comprador.
- Nunca mostrar o painel a meio.

### F5 · Cliente torna-se vendedor
1. Perfil → "Vender no RIZZ".
2. Onboarding (2 passos): nome da loja → categoria/zona → confirmar.
3. Loja criada (`pending` → `active` na demo).
4. Sheet de sucesso: "Loja criada" + "Abrir modo vendedor" (primário) / "Continuar a comprar" (secundário).
5. Carrinho e dados intactos.

### F6 · Troca de modo
1. **Comprador → Vendedor:** Perfil → pill "Modo comprador" (ou "A minha loja") → sheet com resumo da loja → "Mudar para vendedor".
2. **Vendedor → Comprador:** avatar `KS` no topo direito → sheet "Kota Studio · Modo vendedor" → "Continuar como comprador".
3. Ação: `switchMode()` (persiste + `ping`) e `context.go(destino)`.
4. Reset ao root do destino. Sem animação chamativa (transição instantânea ou fade de 150 ms).
5. Back no root do vendedor → volta a comprador (sem diálogo).

### F7 · Deep link (web e mobile)
- `/product/x`, `/store/x` → abrem em qualquer modo.
- `/cart`, `/checkout`, `/orders`, `/wallet` em modo vendedor → GATE-B com "Mudar para comprador e continuar".
- `/seller/orders` em modo comprador com loja → GATE-V.
- `/seller/orders` sem loja → ONB.
- Guest em `/seller` → LOGIN com `redirect` de retorno.
- O gate guarda a URL de destino e retoma-a após a troca (sem perder o link).

### F8 · Auto-compra
- No checkout, se alguma linha tiver `storeId == conta.loja.storeId`:
  - banner "Não podes comprar da tua própria loja.";
  - linha marcada;
  - botão Pagar desativado;
  - CTA "Remover artigos da minha loja".
- Vale também para o vendedor em modo comprador.

### F9 · Guest
- Só comprador. Pode explorar, favoritar, encher carrinho e finalizar (encomenda local).
- Perfil mostra "Entrar ou criar conta" no lugar da loja.
- Nunca vê "Vender no RIZZ" sem conta.

### F10 · Logout
- Limpa sessão, modo e retorna a guest.
- Carrinho/favoritos **podem** ficar (decisão atual: ficam). Não limpar dados do dispositivo sem confirmação.

---

## 6. UI/UX — desenho das peças

### 6.1 Seletor no Perfil (comprador)
- Logo abaixo do cartão de perfil, uma **pill** discreta:
  - com loja: `🏪 Modo comprador · Mudar` (fundo `card`, borda `line`);
  - sem loja: `＋ Vender no RIZZ` (fundo `orangeSoft`, texto `orangeDark`).
- Nunca dois CTAs concorrentes. Uma pill, uma ação.

### 6.2 Avatar no vendedor
- O `KS` atual passa a ser tocável.
- Abre um bottom sheet (padrão `showRizzSheet`):
  - loja + estado ("Loja ativa");
  - item "Continuar como comprador";
  - item "Definições", "Ajuda", "Notificações";
  - "Terminar sessão" (danger).
- Resolve de passagem a lacuna de o vendedor não ter acesso a definições/ajuda.

### 6.3 Gate (ecrã)
- Ícone + título + 1 frase + CTA primário + "Voltar".
- Exemplo (comprador preso no modo vendedor):
  - Título: **"Estás em modo vendedor"**
  - Texto: "Para comprar, volta ao modo comprador. O teu carrinho fica como está."
  - CTA: **"Mudar para comprador"**
- Exemplo (vendedor sem loja):
  - Título: **"Abre a tua loja no RIZZ"**
  - CTA: **"Começar a vender"**

### 6.4 Onboarding de loja
- 2 ecrãs, máximo.
- Campo nome (pré-preenchido com o nome da conta), categoria, zona.
- Sem pedir IBAN agora (fica para Definições da loja).
- Estado final "em análise" com opção de explorar.

### 6.5 Microcopy
- `Modo comprador` / `Modo vendedor` — sempre com "Modo", para não parecer outra conta.
- Evitar "Entrar como vendedor" no seletor de modo (confunde com login). Usar "Mudar para vendedor".
- "A minha loja" no comprador; "Loja" no vendedor.

### 6.6 Acessibilidade
- Alvos ≥ 44×44.
- A pill do modo com `Semantics(label: 'Modo atual: comprador. Mudar para vendedor.')`.
- Não depender só de cor para o estado da loja (texto + ícone).
- O gate tem `focus` no CTA para leitores de ecrã.

---

## 7. Riscos e mitigação

| # | Risco | Prob. | Impacto | Mitigação |
|---|---|---|---|---|
| R1 | Loop de redirecionamento ao trocar de modo | Média | Alto | `redirect` só lê estado; gates são widgets; troca faz `ping` + `go` |
| R2 | Perder carrinho/favoritos ao trocar | Baixa | Alto | Estado em providers globais, não na rota; teste explícito |
| R3 | Link partilhado abrir no modo errado | Média | Médio | Gate com retoma da URL; nunca auto-switch silencioso |
| R4 | Sessão antiga (v2) quebrar | Alta | Médio | Chave `v3` + leitura de `v2` + migração + teste |
| R5 | Identidade da loja inconsistente | Alta | Alto | Unificar antes: `storeId` canónico + nome vindo do catálogo |
| R6 | Auto-compra | Média | Alto | Validação no checkout + teste |
| R7 | Carteiras misturadas | Média | Alto | Modelos e ecrãs separados; nunca somar |
| R8 | Notificação abrir ecrã do outro modo | Média | Médio | Campo `surface` na notificação + switch antes de navegar |
| R9 | Back no vendedor sair da app | Média | Baixo | `PopScope` no `SellerShell` |
| R10 | Dois `StatefulShellRoute` a perder stack | Certa | Baixo | Aceite: reset ao root; documentado |
| R11 | Testes existentes a falhar | Alta | Médio | Atualizar `auth_test` para o novo modelo |
| R12 | Vendedor sem acesso a definições/ajuda | Certa | Médio | Avatar sheet resolve |

### Dívida a resolver **antes** de aplicar
**Nome da loja:** a sessão diz `Kota Studio`, o catálogo diz `Kula Studio` (`storeId: 'kula'`) e os produtos têm marca `Kota Studio`. Para o bloqueio de auto-compra e para a UI, tem de haver **um** `storeId` e **um** nome.
Recomendação: `storeId: 'kula'`, nome público `Kota Studio` (alinhar o seed e os ecrãs). Alternativa: manter `Kula Studio` e alinhar a sessão/produtos. Escolher uma e não voltar atrás.

---

## 8. Migração de dados

### Antes (`rizz.auth.v2`)
```json
{ "session": { "name": "…", "phone": "…", "role": "vendedor", "storeName": "Kota Studio" }, "guest": false }
```

### Depois (`rizz.auth.v3`)
```json
{
  "session": {
    "name": "…",
    "phone": "…",
    "storeId": "kula",
    "storeStatus": "active",
    "activeMode": "vendedor"
  },
  "guest": false
}
```

### Regras
- `role: vendedor` → `storeId: 'kula'`, `storeStatus: active`, `activeMode: vendedor`.
- `role: cliente` → `storeId: null`, `storeStatus: none`, `activeMode: comprador`.
- Sem `session` → guest.
- Ler `v3`; se não existir, ler `v2`; escrever sempre `v3`.
- Nunca apagar `v2` (rollback seguro).

---

## 9. Plano de implementação

### Fase A — Fundação (sem UI)
- `state/auth.dart`: `AuthSession` v3, `StoreStatus`, `activeMode`, `hasStore`, `switchMode()`, migração.
- `state/providers.dart`: nada a mudar (carteira do comprador fica como está).
- Testes: migração, persistência do modo, invariantes I1–I3.

### Fase B — Router e gates
- `app/app_router.dart`: `redirect` mínimo; remover `role`; `initialLocation` inalterado.
- `app/app_shell.dart`: `BuyerOnly` quando vendedor.
- `features/seller/seller_shell.dart`: gate/onboarding + `PopScope`.
- Novo `core/widgets/mode_gate.dart`.
- `features/auth/splash_screen.dart`: destino por `activeMode`.
- Testes: matriz de rotas (12 casos).

### Fase C — UI
- `profile_screen.dart`: pill de modo / "Vender no RIZZ".
- `seller_shell.dart` ou `seller_widgets.dart`: avatar tocável + sheet.
- Novo `features/seller/seller_onboarding_screen.dart`.
- Microcopy e estados de loja.
- Testes de widget: troca de modo, gate, onboarding.

### Fase D — Regras
- `checkout_screen.dart`: bloqueio de auto-compra.
- `wallet_screen.dart`: rótulos "Saldo para compras".
- `seller_dashboard_screen.dart`: "Recebimentos da loja" (já está "Disponível para levantamento").
- Testes: auto-compra, carteiras.

### Fase E — Fecho
- `flutter analyze`, `flutter test`, build web + APK, screenshots dos novos ecrãs.
- Atualizar `design/proposal.html` com o seletor de modo e o gate.

---

## 10. Matriz de testes

| # | Caso | Esperado |
|---|---|---|
| T1 | v2 vendedor → arranque | migra, abre `/seller` |
| T2 | v2 cliente → arranque | migra, abre `/` |
| T3 | trocar para vendedor e reiniciar | abre em `/seller` |
| T4 | trocar para comprador e reiniciar | abre em `/` |
| T5 | vendedor abre `/cart` | GATE-B, URL mantém-se |
| T6 | comprador com loja abre `/seller` | GATE-V |
| T7 | comprador sem loja abre `/seller` | ONB |
| T8 | guest abre `/seller` | LOGIN |
| T9 | vendedor abre `/product/x` | abre (pré-visualização) |
| T10 | vendedor finaliza compra de outra loja | sucesso |
| T11 | vendedor tenta comprar da própria loja | bloqueado |
| T12 | troca de modo mantém carrinho | 2 artigos intactos |
| T13 | loja `pending` | estado de espera, sem painel |
| T14 | logout | guest, modo comprador |
| T15 | back no root do vendedor | modo comprador |
| T16 | notificação de vendedor | muda de modo e abre o destino |

---

## 11. Decisões confirmadas

| # | Decisão | Recomendação |
|---|---|---|
| D1 | Onde vive o seletor de modo? | **Perfil (pill) + avatar do vendedor.** Não na bottom nav |
| D2 | Link para o outro modo: gate ou troca automática? | **Gate explícito**, exceto `product`/`store` |
| D3 | Bloquear compra da própria loja? | **Sim**, no checkout |
| D4 | Nome canónico da loja | **`storeId: 'kula'` + "Kota Studio"** (alinhar seed) |
| D5 | Back no root do vendedor | **Volta ao modo comprador** |

---

## 12. Fora de âmbito (para não crescer)

- Aprovação real de lojas, KYC, IBAN e payouts.
- Equipas/membros por loja.
- Notificações push por superfície.
- Backend, autenticação real, pagamentos.
- App separada de vendedor.

---

## 13. Correções ao relatório anterior

- O vendedor **tem** ecrã de detalhe de pedido (`/seller/orders/:id`); a auditoria anterior dizia que não.
- `markReady` atualiza o estado em memória, mas **não persiste** — confirma-se.
- O Perfil mostrava "versão 1.0.0" hardcoded; agora acompanha o `pubspec` (1.3.0).

---

## 14. Estado de aplicação (v1.1)

### Aplicado

- **Sessão v3** (`state/auth.dart`): `AuthSession` com `storeId`, `storeName`, `storeStatus` e `activeMode`; `hasStore`, `canSell`, `homeLocation`; migração automática de `rizz.auth.v2` para `rizz.auth.v3`.
- **Modos sem logout:** `switchMode()` persiste o modo ativo; `createStore()` transforma uma conta compradora em vendedora (com estado `pending` opcional).
- **Router mínimo** (`app_router.dart`): sem redirecionamentos forçados entre modos; `/seller/onboarding` é rota top-level; rotas transacionais do comprador embrulhadas em `BuyerOnly`.
- **Gates explícitos** (`core/widgets/mode_gate.dart`): `toBuyer`, `toSeller`, `noStore`, `pending`, `signIn`; `BuyerOnly` troca de modo no local, sem perder o URL.
- **Shells:** `app_shell.dart` mostra GATE-B quando o modo é vendedor; `seller_shell.dart` valida sessão/loja/estado e o back no root volta ao modo comprador (`PopScope`).
- **Seletor de modo:** pill no Perfil do comprador (com loja → sheet "Abrir modo vendedor"; sem loja → onboarding) e avatar do vendedor nos 4 ecrãs do painel, abrindo o `SellerAccountSheet` (continuar como comprador, definições, notificações, ajuda, terminar sessão).
- **Onboarding de loja** (`seller_onboarding_screen.dart`) com pré-visualização do nome e criação imediata na demo.
- **Auto-compra bloqueada:** aviso `_OwnStoreWarning` no checkout, remoção dos artigos da própria loja e botão de pagamento desativado.
- **Carteiras separadas:** "Saldo para compras" na carteira e no Perfil; o painel do vendedor mantém "Disponível para levantamento".
- **Seed:** `storeId: 'kula'` com nome público **"Kota Studio"** (`@kotastudio`).
- **Login/registo:** pré-seleção de **Cliente**; depois do login navega por `auth.homeLocation`.
- **Testes:** 42 testes a passar, incluindo `auth_test.dart` (11 casos), `mode_gate_test.dart` (3 widget tests) e `seller_flow_test.dart` atualizado para escolher o papel Vendedor.
- **Build:** `flutter analyze` sem problemas; web e APK `1.3.0+5`.
  - APK: `RIZZ-v1.3.0.apk` (no Desktop e em Downloads), 59,7 MB.
  - SHA-256: `21DBDA10628B66F76D5C447B9261696650593BF8454CE5EE3FE75C1E3EFB28CD`.
  - Capturas novas em `design/app-shots/`: `mode-profile.png`, `gate-buyer-mode.png`, `gate-no-store.png`, `gate-pending.png`, `seller-onboarding.png`, `checkout-own-store.png`.

### Ainda não aplicado (fora de âmbito desta fase)

- **T16** (notificação de vendedor que muda de modo e abre o destino): o sheet de notificações existe, mas não há deep link nem push.
- Aprovação real de lojas, persistência de `markReady`, backend e payouts.
- Painel web do vendedor e app separada.

# ZENVY — Documentação Completa do Projeto

## O QUE É O ZENVY

O Zenvy é uma plataforma SaaS (Software as a Service) que permite a qualquer pessoa criar uma loja online em minutos e receber pedidos diretamente pelo WhatsApp. É direcionado ao mercado angolano, com preços em Kwanzas e WhatsApp como canal principal de vendas.

**Problema que resolve:** Vendedores informais e pequenos negócios em Angola não têm forma fácil de mostrar os seus produtos online. O Zenvy resolve isso em 2 minutos, sem necessidade de conhecimentos técnicos.

**Link em produção:** https://zenvy-mu.vercel.app

---

## STACK TECNOLÓGICA

### Frontend
- **React 18** — biblioteca de interface
- **Vite 6** — bundler e servidor de desenvolvimento
- **React Router v6** — navegação entre páginas
- **TanStack Query (React Query)** — gestão de estado do servidor, cache e loading states
- **Tailwind CSS** — estilização utility-first
- **Framer Motion** — animações e transições
- **Recharts** — gráficos e visualizações
- **Sonner** — notificações toast
- **Lucide React** — ícones

### Backend
- **Supabase** — base de dados PostgreSQL, autenticação, storage de ficheiros
- **Supabase Realtime** — pedidos em tempo real via WebSocket
- **Supabase Storage** — upload e armazenamento de imagens

### Deploy
- **Vercel** — hosting e deploy automático
- **vercel.json** — configuração de rewrites para SPA

---

## ESTRUTURA DE FICHEIROS

```
Zenvy/
├── public/
│   ├── sw.js              — Service Worker (PWA, cache, notificações push)
│   ├── manifest.json      — Configuração PWA (ícones, nome, cores)
│   ├── offline.html       — Página mostrada quando sem internet
│   ├── robots.txt         — Configuração para motores de busca
│   └── sitemap.xml        — Mapa do site para SEO
│
├── src/
│   ├── api/
│   │   ├── db.js          — Todas as operações com a base de dados (CRUD)
│   │   └── supabaseClient.js — Inicialização do cliente Supabase
│   │
│   ├── components/
│   │   ├── interface/     — Componentes UI base (botões, inputs, dialogs, etc.)
│   │   ├── loja/          — Componentes da loja pública
│   │   │   ├── BuyFormModal.jsx      — Modal antigo de compra (1 produto)
│   │   │   ├── CartDrawer.jsx        — Carrinho lateral com checkout completo
│   │   │   ├── ProductDetailModal.jsx — Modal de detalhe do produto
│   │   │   ├── StoreHead.jsx         — Meta tags SEO dinâmicas da loja
│   │   │   └── ViralFooter.jsx       — Rodapé viral "Criado com Zenvy"
│   │   ├── painel/        — Componentes do painel de gestão
│   │   │   ├── DashboardLayout.jsx   — Layout principal com sidebar e header
│   │   │   ├── OnboardingGuide.jsx   — Guia de primeiros passos
│   │   │   └── Sidebar.jsx           — Menu lateral de navegação
│   │   ├── produtos/      — Componentes de gestão de produtos
│   │   │   ├── ProductCard.jsx       — Card de produto no painel
│   │   │   └── ProductFormDialog.jsx — Formulário de criar/editar produto
│   │   ├── ui/            — Componentes Radix UI (card, button, tabs, etc.)
│   │   ├── AdvancedDashboard.jsx — Dashboard com analytics reais
│   │   ├── ErrorBoundary.jsx     — Captura erros React e mostra UI amigável
│   │   ├── Loading.jsx           — Componentes de loading (spinner, skeleton)
│   │   ├── OnboardingModal.jsx   — Modal de onboarding para novos utilizadores
│   │   ├── PageHeader.jsx        — Header universal com botão voltar
│   │   ├── PWAInstallPrompt.jsx  — Prompt de instalação da PWA
│   │   ├── SearchComponent.jsx   — Componente de pesquisa reutilizável
│   │   ├── SmartRedirect.jsx     — Redirecionamento inteligente pós-login
│   │   └── ZenvyLogo.jsx         — Logo do Zenvy (SVG)
│   │
│   ├── ganchos/           — Custom hooks React
│   │   ├── use-mobile.jsx        — Detecta se é dispositivo móvel
│   │   ├── useAnalytics.js       — Analytics reais (receita, produtos, clientes)
│   │   ├── useI18n.js            — Internacionalização
│   │   ├── useQueryError.js      — Tratamento de erros de queries
│   │   ├── useRealtime.js        — Supabase Realtime (pedidos em tempo real)
│   │   └── useVisits.js          — Rastreamento e estatísticas de visitas
│   │
│   ├── lib/
│   │   ├── advancedAnalytics.js  — Serviço de analytics avançado
│   │   ├── analytics.js          — Analytics básico
│   │   ├── AuthContext.jsx       — Contexto de autenticação global
│   │   ├── backupService.js      — Backup e exportação de dados
│   │   ├── backupSystem.js       — Sistema de backup automático
│   │   ├── CartContext.jsx       — Contexto do carrinho de compras
│   │   ├── crmService.js         — Serviço de CRM (gestão de clientes)
│   │   ├── errorTracking.js      — Rastreamento de erros
│   │   ├── i18n.js               — Configuração de internacionalização
│   │   ├── inventoryService.js   — Gestão de inventário e stock
│   │   ├── notifications.js      — Sistema de notificações push
│   │   ├── PageNotFound.jsx      — Página 404
│   │   ├── plans.js              — Configuração do plano gratuito
│   │   ├── query-client.js       — Configuração do TanStack Query
│   │   ├── utils.js              — Funções utilitárias
│   │   └── whatsappService.js    — Integração WhatsApp Business
│   │
│   ├── paginas/           — Páginas da aplicação
│   │   ├── Admin.jsx             — Painel de administração
│   │   ├── AdvancedSettings.jsx  — Configurações avançadas
│   │   ├── CreateStore.jsx       — Criação de loja (6 passos)
│   │   ├── Dashboard.jsx         — Dashboard principal
│   │   ├── Landing.jsx           — Página inicial (marketing)
│   │   ├── Login.jsx             — Login, registo e recuperação de password
│   │   ├── Orders.jsx            — Gestão de pedidos
│   │   ├── Payment.jsx           — Página de pagamento
│   │   ├── PaymentGate.jsx       — Gateway de pagamento (Multicaixa/Transferência)
│   │   ├── Plans.jsx             — Página do plano gratuito
│   │   ├── Privacy.jsx           — Política de privacidade
│   │   ├── Products.jsx          — Gestão de produtos
│   │   ├── PublicStore.jsx       — Loja pública (vista pelo cliente)
│   │   ├── StoreSettings.jsx     — Configurações da loja
│   │   └── Terms.jsx             — Termos de serviço
│   │
│   ├── utils/
│   │   ├── index.js              — Exportações utilitárias
│   │   └── sanitize.js           — Sanitização de dados (segurança XSS)
│   │
│   ├── App.jsx            — Componente raiz com rotas e providers
│   ├── index.css          — Estilos globais e classes Tailwind customizadas
│   └── main.jsx           — Ponto de entrada, registo do Service Worker
│
├── entidades/             — Definições de entidades da base de dados
├── .env                   — Variáveis de ambiente (não vai para Git)
├── vercel.json            — Configuração Vercel (rewrites SPA + headers segurança)
├── vite.config.js         — Configuração Vite (alias, dedupe, porta)
├── tailwind.config.js     — Configuração Tailwind CSS
├── supabase-schema.sql    — Schema original da base de dados
└── migration-v2.sql       — Migrações v2 (carrinho, visitas, realtime)
```

---

## ESTRUTURA DA BASE DE DADOS

### Tabelas Principais

**profiles**
- `id` — UUID (referência auth.users)
- `full_name` — nome completo
- `email` — email
- `role` — 'user' ou 'admin'
- `created_at` — data de criação

**stores**
- `id` — UUID
- `store_name` — nome da loja
- `store_slug` — URL único (ex: boutique-da-maria)
- `whatsapp_number` — número WhatsApp
- `description` — descrição
- `logo_url` — URL do logo
- `theme_color` — cor do tema (orange/blue/green/purple/red)
- `plan` — plano ('free')
- `plan_paid` — se o plano está pago
- `city` — cidade
- `delivery_zones` — zonas de entrega
- `business_hours` — horário de funcionamento
- `instagram` — username Instagram
- `facebook` — username Facebook
- `category` — categorias (até 3)
- `created_by` — referência ao utilizador dono

**products**
- `id` — UUID
- `name` — nome do produto
- `price` — preço em Kwanzas
- `description` — descrição
- `image_url` — URL da imagem
- `store_id` — referência à loja
- `active` — se está visível na loja
- `created_at` — data de criação

**orders**
- `id` — UUID
- `store_id` — referência à loja
- `product_id` — referência ao produto
- `product_name` — nome do produto (snapshot)
- `product_price` — preço (snapshot)
- `quantity` — quantidade
- `customer_name` — nome do cliente
- `customer_phone` — telefone do cliente
- `customer_address` — morada do cliente
- `whatsapp_message` — mensagem enviada pelo WhatsApp
- `status` — 'novo', 'em_andamento', 'concluido'
- `order_group` — agrupa pedidos do mesmo carrinho
- `created_at` — data do pedido

**store_visits**
- `id` — UUID
- `store_id` — referência à loja
- `visitor_id` — ID único do visitante (localStorage)
- `visited_at` — data/hora da visita
- `date` — data (para agrupamento)
- `referrer` — de onde veio o visitante
- `user_agent` — browser/dispositivo

---

## FLUXO DE AUTENTICAÇÃO

### Registo
1. Utilizador preenche nome, email e password
2. Supabase cria conta em `auth.users`
3. Trigger automático cria registo em `profiles`
4. Se email confirmation desligado → login direto
5. Se ligado → email de confirmação enviado
6. Após confirmar → redireciona para `/criar-loja`

### Login
1. Utilizador insere email e password
2. Supabase valida credenciais
3. `AuthContext.loadUser()` é chamado:
   - Carrega perfil da tabela `profiles`
   - Carrega lojas do utilizador em paralelo
   - Define `hasStore = true/false`
   - Define `isLoadingAuth = false`
4. `GuestRoute` deteta `isAuthenticated = true`:
   - Se `hasStore = true` → redireciona para `/dashboard`
   - Se `hasStore = false` → redireciona para `/criar-loja`

### Recuperação de Password
1. Utilizador clica "Esqueci a password"
2. Insere email
3. Supabase envia email com link de reset
4. Utilizador clica no link → redireciona para `/login`
5. Supabase atualiza a sessão automaticamente

### Proteção de Rotas
- **GuestRoute** — bloqueia utilizadores autenticados (login, landing)
- **ProtectedRoute** — bloqueia utilizadores não autenticados (dashboard, produtos, etc.)
- Redirecionamento automático com preservação do destino original

---

## FLUXO DE CRIAÇÃO DE LOJA (6 PASSOS)

**Passo 1 — Nome do negócio**
- Nome da loja (mínimo 2 caracteres)
- URL único gerado automaticamente a partir do nome
- Validação de slug único na base de dados

**Passo 2 — Contacto & Localização**
- Número WhatsApp (obrigatório)
- Cidade (obrigatório)
- Zonas de entrega (opcional)

**Passo 3 — Sobre o negócio**
- Categorias (até 3 de 12 disponíveis)
- Descrição (mínimo 10 caracteres)

**Passo 4 — Redes sociais & Horário**
- Instagram (opcional)
- Facebook (opcional)
- Horário de funcionamento (seleção rápida ou personalizado)

**Passo 5 — Visual da loja**
- 5 cores de tema (laranja, azul, verde, roxo, vermelho)
- Preview em tempo real da loja
- Upload de logo (opcional)

**Passo 6 — Confirmação**
- Resumo de todos os dados
- Botão "Criar loja 🚀"
- Após criar: opção de ver loja ou ir para dashboard

---

## FLUXO DO CLIENTE NA LOJA PÚBLICA

**URL:** `/loja/[slug-da-loja]`

1. Cliente acede ao link da loja
2. Visita é registada automaticamente (analytics)
3. Vê header com logo, nome, cidade, horário, Instagram
4. Pesquisa produtos (aparece com 6+ produtos)
5. Clica num produto para ver detalhes
6. Clica "Adicionar" → produto vai para o carrinho
7. Badge no botão flutuante mostra quantidade no carrinho
8. Clica no carrinho → abre gaveta lateral
9. Pode ajustar quantidades ou remover produtos
10. Clica "Finalizar pedido" → passo de checkout
11. Preenche nome (obrigatório), telefone e morada (opcionais)
12. Clica "Enviar pedido pelo WhatsApp"
13. Mensagem formatada com todos os produtos é gerada
14. WhatsApp abre com a mensagem pronta
15. Pedido é registado automaticamente na base de dados

---

## PAINEL DE GESTÃO (DASHBOARD)

### Dashboard Principal `/dashboard`
- KPIs: produtos (X/5), pedidos totais, visitas hoje, visitantes únicos
- Link da loja com botão copiar
- Gráfico de pedidos dos últimos 7 dias
- Gráfico de visitas dos últimos 14 dias
- Lista de produtos recentes
- Lista de pedidos recentes
- Realtime: novos pedidos aparecem instantaneamente

### Produtos `/dashboard/products`
- Grid de todos os produtos
- Pesquisa em tempo real
- Adicionar produto (nome, preço, descrição, foto)
- Editar produto existente
- Eliminar produto (com confirmação)
- Upload de imagem com compressão automática
- Limite de 5 produtos no plano gratuito

### Pedidos `/dashboard/orders`
- Lista de todos os pedidos
- Filtros por estado (Todos / Novo / Em andamento / Concluído)
- Contador de pedidos novos por filtro
- Atualizar estado de cada pedido
- Ver nome do cliente e mensagem WhatsApp
- Realtime: novos pedidos aparecem sem refresh

### Configurações `/dashboard/settings`
- Editar nome, URL, WhatsApp, descrição
- Trocar logo
- Trocar cor do tema
- Ver link da loja em tempo real

### Plano `/dashboard/plans`
- Informação sobre o plano gratuito
- Lista de funcionalidades incluídas
- Limite de 5 produtos

### Avançado `/dashboard/advanced`
- Configurações de notificações push
- Configuração WhatsApp Business
- Backup automático de dados
- Alertas de inventário
- Configurações de analytics e privacidade

---

## ANALYTICS E ESTATÍSTICAS

### Visitas da Loja
- Rastreamento automático de cada visita
- ID único por visitante (localStorage, sem cookies)
- Visitas hoje, total de visitas, visitantes únicos
- Gráfico de visitas por dia (14 dias)
- Referrer (de onde veio o visitante)

### Analytics de Negócio (Dashboard Avançado)
- Receita total por período (7/30/90 dias)
- Gráfico de receita por dia
- Produtos mais vendidos com receita e quantidade
- Top clientes por valor gasto
- Taxa de retenção de clientes
- Ticket médio por pedido

---

## SISTEMA DE REALTIME

Usando Supabase Realtime (WebSocket):

- **Pedidos novos** → aparecem instantaneamente no dashboard
- **Toast notification** → "🛒 Novo pedido de [cliente]!"
- **Notificação push** → se o browser tiver permissão
- **Badge na sidebar** → contador de pedidos novos atualiza em tempo real
- **Produtos** → atualizações refletem imediatamente

---

## SEGURANÇA

### Row Level Security (RLS)
Todas as tabelas têm RLS ativo:
- Utilizadores só veem os seus próprios dados
- Lojas só visíveis se `plan = 'free'` ou `plan_paid = true`
- Produtos só visíveis se `active = true`
- Qualquer pessoa pode criar pedidos (loja pública)
- Visitas podem ser inseridas por qualquer pessoa

### Sanitização de Dados
- `sanitize.js` — remove tags HTML e caracteres perigosos
- Proteção contra XSS em todos os inputs
- URLs de imagens validadas antes de guardar
- Slugs validados para conter apenas caracteres seguros

### Autenticação
- JWT tokens geridos pelo Supabase
- Refresh automático de tokens
- Logout limpa toda a sessão

### Headers de Segurança (Vercel)
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: DENY`
- `X-XSS-Protection: 1; mode=block`
- `Referrer-Policy: strict-origin-when-cross-origin`

---

## PWA (Progressive Web App)

- **Instalável** no telemóvel como app nativa
- **Offline** — páginas em cache funcionam sem internet
- **Service Worker** — cache de assets, estratégia network-first
- **Notificações push** — alertas de novos pedidos
- **Manifest** — ícones, nome, cores, orientação
- **Prompt de instalação** — aparece automaticamente após 10 segundos

---

## LOOP VIRAL

Cada loja pública tem:
- Banner flutuante "Criado com Zenvy — Cria a tua grátis!" (aparece após 3 segundos)
- Rodapé estático com link para criar loja
- Cada cliente que visita uma loja pode tornar-se um novo vendedor

---

## PAINEL DE ADMINISTRAÇÃO `/admin`

Apenas acessível a utilizadores com `role = 'admin'` na tabela `profiles`.

- Estatísticas globais (lojas, utilizadores, produtos, pedidos)
- Lista de todas as lojas com estado e plano
- Ativar/desativar lojas (confirmar pagamentos)
- Lista de todos os utilizadores
- Pesquisa em tempo real

---

## VARIÁVEIS DE AMBIENTE

```
VITE_SUPABASE_URL=https://[projeto].supabase.co
VITE_SUPABASE_ANON_KEY=[chave anónima]
VITE_MULTICAIXA_ENTITY=[entidade]
VITE_MULTICAIXA_REF=[referência]
VITE_BANK_NAME=[nome do banco]
VITE_BANK_HOLDER=[titular da conta]
VITE_IBAN=[IBAN]
```

---

## COMO CORRER LOCALMENTE

```bash
# Instalar dependências
npm install

# Criar ficheiro .env com as variáveis acima

# Correr em desenvolvimento
npm run dev

# Build para produção
npm run build

# Deploy para Vercel
vercel --prod
```

---

## MIGRAÇÕES SQL NECESSÁRIAS

Executar no Supabase SQL Editor:

1. `supabase-schema.sql` — schema base (profiles, stores, products, orders)
2. `migration-v2.sql` — v2 (quantity, customer_phone, store_visits, realtime)

---

## LIMITAÇÕES ATUAIS

| Limitação | Detalhe |
|---|---|
| Pagamentos manuais | Vendedor confirma manualmente, admin valida |
| Máximo 5 produtos | Limite do plano gratuito |
| Sem multi-loja | Cada conta tem apenas 1 loja |
| Sem gestão de entregas | Sem tracking de envios |
| Sem chat integrado | Comunicação via WhatsApp externo |

---

## ROADMAP FUTURO

1. Pagamentos automáticos via Multicaixa Express API
2. Mais de 5 produtos (planos pagos)
3. Programa de afiliados
4. Templates de loja prontos
5. Geração automática de descrições com IA
6. Expansão para Moçambique e Brasil

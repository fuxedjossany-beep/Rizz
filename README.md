# RIZZ

Marketplace de moda urbana, tecnologia e acessórios para Angola. Duas
superfícies na mesma conta: comprar e vender.

- **`rizz_app/`** — a aplicação Flutter (Android, web, iOS), v1.7.0. É o produto:
  catálogo, carrinho, checkout, encomendas, carteira e espaço de vendedor, com
  contas locais e persistência no dispositivo.
- **`rizz_app/supabase/schema.sql`** — tabelas, políticas e trigger do projecto
  Supabase (perfis, lojas, produtos, encomendas).
- **Raiz** — configuração e esquema do protótipo web (Vite/Base44) que antecedeu
  a app Flutter.

## Aplicação Flutter

Requer Flutter 3.47+ / Dart 3.13+.

```bash
cd rizz_app
flutter pub get
flutter run -d chrome        # ou: flutter run
flutter test                 # 55 testes
flutter analyze              # sem problemas
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
flutter build web --release  # build/web
```

O README detalhado (arquitectura, ecrãs, estado, capturas) está em
[`rizz_app/README.md`](rizz_app/README.md).

## Supabase

O cliente arranca no lançamento (`rizz_app/lib/core/supabase/`) e a app
continua offline-first: se a rede ou o projecto falharem, o marketplace abre
na mesma com os dados locais.

1. No painel do Supabase, abre **SQL Editor** e corre
   [`rizz_app/supabase/schema.sql`](rizz_app/supabase/schema.sql) uma vez.
2. A URL e a chave publicável estão em
   `rizz_app/lib/core/supabase/supabase_config.dart`. Para outro projecto:
   `flutter run --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=…`.

A chave é publicável por desenho; a protecção vem das políticas RLS do schema.
A sincronização das telas com as tabelas é o passo seguinte — o schema já usa
os ids e os payloads da app.

## Estado actual

- Entrada única com arte própria; Google, Apple e telefone com fluxos separados.
- Splash claro com o logótipo “rizz” animado (o “r” primeiro).
- Lojas reais e isoladas por conta, envio/entregas e promoções por loja.
- 55 testes, `flutter analyze` limpo.

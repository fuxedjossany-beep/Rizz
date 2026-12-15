import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/store.dart';
import 'providers.dart';

/// What the person chose when signing in. It is only used by the login and
/// sign-up forms; once inside the app the [AppMode] decides which shell shows.
enum AuthRole { cliente, vendedor }

extension AuthRoleLabel on AuthRole {
  String get label => this == AuthRole.vendedor ? 'Vendedor' : 'Cliente';

  String get actionLabel => this == AuthRole.vendedor
      ? 'Entrar como vendedor'
      : 'Entrar como cliente';
}

/// How the person came in. It is remembered on the device so the entry screen
/// can say "Última entrada com Google" instead of guessing.
enum AuthMethod { google, apple, phone }

extension AuthMethodLabel on AuthMethod {
  String get label => switch (this) {
    AuthMethod.google => 'Google',
    AuthMethod.apple => 'Apple',
    AuthMethod.phone => 'Telefone',
  };

  /// Phrase used by the entry screen chip.
  String get lastEntryLabel => 'Última entrada com $label';
}

/// A store belongs to the account, not to a separate login. New stores are
/// created active so the seller can publish right away.
enum StoreStatus { none, active, suspended }

extension StoreStatusLabel on StoreStatus {
  String get label => switch (this) {
    StoreStatus.none => 'Sem loja',
    StoreStatus.active => 'Loja ativa',
    StoreStatus.suspended => 'Loja suspensa',
  };

  bool get canSell => this == StoreStatus.active;
}

/// Which surface the person is using right now. Switching modes never logs out
/// and never touches the cart, favourites or addresses.
enum AppMode { comprador, vendedor }

extension AppModeLabel on AppMode {
  String get label =>
      this == AppMode.vendedor ? 'Modo vendedor' : 'Modo comprador';

  String get homeLocation => this == AppMode.vendedor ? '/seller' : '/';

  AppMode get other =>
      this == AppMode.vendedor ? AppMode.comprador : AppMode.vendedor;
}

class AuthSession {
  const AuthSession({
    required this.name,
    required this.phone,
    this.method = AuthMethod.phone,
    this.accountKey = '',
    this.storeId,
    this.storeName,
    this.storeStatus = StoreStatus.none,
    this.activeMode = AppMode.comprador,
    this.storeOpen = true,
  });

  final String name;
  final String phone;

  /// How this session came in. Provider sessions have no phone number.
  final AuthMethod method;

  /// The key of the account record on this device. Phone accounts use the
  /// digits of the number; Google/Apple accounts use the method name.
  final String accountKey;
  final String? storeId;
  final String? storeName;
  final StoreStatus storeStatus;
  final AppMode activeMode;

  /// Whether the store is accepting orders. It belongs to the account, so it
  /// survives mode switches, restarts and logout/login on this device.
  final bool storeOpen;

  bool get hasStore => storeId != null && storeStatus != StoreStatus.none;

  bool get canSell => hasStore && storeStatus.canSell;

  /// Provider entries have no phone; the profile screen keeps the contact
  /// number, so the session only needs a stable account key.
  String get resolvedAccountKey => accountKey.isNotEmpty
      ? accountKey
      : phone.replaceAll(RegExp(r'[^0-9]'), '');

  String get homeLocation =>
      activeMode == AppMode.vendedor && canSell ? '/seller' : '/';

  AuthSession copyWith({
    String? name,
    String? phone,
    AuthMethod? method,
    String? accountKey,
    String? storeId,
    String? storeName,
    StoreStatus? storeStatus,
    AppMode? activeMode,
    bool? storeOpen,
  }) => AuthSession(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    method: method ?? this.method,
    accountKey: accountKey ?? this.accountKey,
    storeId: storeId ?? this.storeId,
    storeName: storeName ?? this.storeName,
    storeStatus: storeStatus ?? this.storeStatus,
    activeMode: activeMode ?? this.activeMode,
    storeOpen: storeOpen ?? this.storeOpen,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'method': method.name,
    'accountKey': accountKey,
    'storeId': storeId,
    'storeName': storeName,
    'storeStatus': storeStatus.name,
    'activeMode': activeMode.name,
    'storeOpen': storeOpen,
  };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final storeId = json['storeId'] as String?;
    final status = StoreStatus.values.firstWhere(
      (status) => status.name == json['storeStatus'],
      orElse: () => storeId == null ? StoreStatus.none : StoreStatus.active,
    );
    return AuthSession(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      method: AuthMethod.values.firstWhere(
        (method) => method.name == json['method'],
        orElse: () => AuthMethod.phone,
      ),
      accountKey: json['accountKey'] as String? ?? '',
      storeId: storeId,
      storeName: json['storeName'] as String?,
      storeStatus: status,
      activeMode: AppMode.values.firstWhere(
        (mode) => mode.name == json['activeMode'],
        orElse: () => AppMode.comprador,
      ),
      storeOpen: json['storeOpen'] as bool? ?? true,
    );
  }

  /// Older builds tied a seller login to a shared store. That link is dropped:
  /// the person signs in and creates their own store.
  factory AuthSession.fromLegacyV2(Map<String, dynamic> json) {
    return AuthSession(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      activeMode: AppMode.comprador,
    );
  }
}

/// The auth state is intentionally tiny: a session or a guest flag.
class AuthState {
  const AuthState({this.session, this.guest = false});

  final AuthSession? session;
  final bool guest;

  bool get isSignedIn => session != null;

  AppMode get activeMode => session?.activeMode ?? AppMode.comprador;

  bool get canSell => session?.canSell ?? false;

  String get homeLocation => session?.homeLocation ?? '/';

  Map<String, dynamic> toJson() => {
    'session': session?.toJson(),
    'guest': guest,
  };

  factory AuthState.fromJson(Map<String, dynamic> json) {
    final rawSession = json['session'];
    return AuthState(
      session: rawSession is Map<String, dynamic>
          ? AuthSession.fromJson(rawSession)
          : null,
      guest: json['guest'] as bool? ?? false,
    );
  }

  factory AuthState.fromLegacyV2(Map<String, dynamic> json) {
    final rawSession = json['session'];
    return AuthState(
      session: rawSession is Map<String, dynamic>
          ? AuthSession.fromLegacyV2(rawSession)
          : null,
      guest: json['guest'] as bool? ?? false,
    );
  }
}

const _authKeyV3 = 'rizz.auth.v3';
const _authKeyV2 = 'rizz.auth.v2';
const _accountsKey = 'rizz.accounts.v1';
const _lastMethodKey = 'rizz.auth.lastMethod';
const _lastPhoneKey = 'rizz.auth.lastPhone';

/// Bridges the Riverpod controller to GoRouter's [refreshListenable] without
/// rebuilding the router (which would lose the navigation stack).
class AuthRefreshNotifier extends ChangeNotifier {
  void ping() => notifyListeners();
}

final authRefresh = AuthRefreshNotifier();

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final current = prefs.getString(_authKeyV3);
    if (current != null) {
      try {
        return AuthState.fromJson(jsonDecode(current) as Map<String, dynamic>);
      } catch (_) {
        return const AuthState();
      }
    }
    final legacy = prefs.getString(_authKeyV2);
    if (legacy != null) {
      try {
        return AuthState.fromLegacyV2(
          jsonDecode(legacy) as Map<String, dynamic>,
        );
      } catch (_) {
        return const AuthState();
      }
    }
    return const AuthState();
  }

  void _commit(AuthState next) {
    state = next;
    ref
        .read(sharedPreferencesProvider)
        .setString(_authKeyV3, jsonEncode(next.toJson()));
    authRefresh.ping();
  }

  /* ------------------------------ accounts ------------------------------- */

  String _phoneKey(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');

  Map<String, dynamic> _readAccounts() {
    final raw = ref.read(sharedPreferencesProvider).getString(_accountsKey);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  void _writeAccounts(Map<String, dynamic> accounts) {
    ref
        .read(sharedPreferencesProvider)
        .setString(_accountsKey, jsonEncode(accounts));
  }

  void _rememberStore(String accountKey, String storeId) {
    final accounts = _readAccounts();
    final current = accounts[accountKey];
    accounts[accountKey] = {
      'name': current is Map<String, dynamic>
          ? current['name'] as String? ?? ''
          : '',
      'storeId': storeId,
    };
    _writeAccounts(accounts);
  }

  Store? _ownStore(String? storeId) {
    if (storeId == null) return null;
    return ref.read(storesProvider.notifier).byId(storeId);
  }

  /* -------------------------------- session ------------------------------ */

  /// The method used the last time someone entered on this device.
  AuthMethod? get lastMethod {
    final raw = ref.read(sharedPreferencesProvider).getString(_lastMethodKey);
    for (final method in AuthMethod.values) {
      if (method.name == raw) return method;
    }
    return null;
  }

  /// The phone of the last account used on this device.
  String? get lastPhone =>
      ref.read(sharedPreferencesProvider).getString(_lastPhoneKey);

  /// Whether any account already exists on this device.
  bool get hasAccounts => _readAccounts().isNotEmpty;

  void _rememberEntry(AuthMethod method, String phone) {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_lastMethodKey, method.name);
    // Provider entries have no number; keep the last real phone so the phone
    // sheet can still prefill it.
    if (phone.isNotEmpty) prefs.setString(_lastPhoneKey, phone);
  }

  String _phoneFromKey(String key) {
    if (key.startsWith('244') && key.length == 12) {
      final rest = key.substring(3);
      return '+244 ${rest.substring(0, 3)} ${rest.substring(3, 6)} '
          '${rest.substring(6)}';
    }
    return '+$key';
  }

  /// Any phone/password combination opens the account registered for that
  /// number on this device. A new number starts as a buyer account; the store
  /// is created in the seller onboarding, never borrowed from someone else.
  void login({required String phone, required AuthRole role}) => _enter(
    phone: phone,
    role: role,
    method: AuthMethod.phone,
    remember: false,
  );

  /// The single entry used by the entry screen: it enters an existing account
  /// or creates one with that number, and remembers how the person came in so
  /// the next visit can show it.
  void enterWithPhone({
    required String phone,
    AuthMethod method = AuthMethod.phone,
  }) => _enter(
    phone: phone,
    role: AuthRole.cliente,
    method: method,
    remember: true,
  );

  /// Google/Apple entry without a backend. It opens the provider account saved
  /// here, links to the device's single account when there is exactly one, or
  /// creates a local provider account. It never asks for a phone number.
  void enterWithProvider(AuthMethod method) {
    final accounts = _readAccounts();
    final String key;
    if (accounts.containsKey(method.name)) {
      key = method.name;
    } else if (accounts.length == 1) {
      key = accounts.keys.first;
    } else {
      key = method.name;
      accounts[key] = {'name': 'Conta ${method.label}', 'storeId': null};
      _writeAccounts(accounts);
    }

    final record = accounts[key];
    final storedName = record is Map<String, dynamic>
        ? record['name'] as String? ?? ''
        : '';
    final storeId = record is Map<String, dynamic>
        ? record['storeId'] as String?
        : null;
    final store = _ownStore(storeId);
    final phone = key == method.name ? '' : _phoneFromKey(key);
    _rememberEntry(method, phone);

    _commit(
      AuthState(
        session: AuthSession(
          name: storedName.isEmpty ? 'Conta ${method.label}' : storedName,
          phone: phone,
          method: method,
          accountKey: key,
          storeId: store?.id,
          storeName: store?.name,
          storeStatus: store == null ? StoreStatus.none : StoreStatus.active,
          activeMode: AppMode.comprador,
        ),
      ),
    );
  }

  void _enter({
    required String phone,
    required AuthRole role,
    required AuthMethod method,
    required bool remember,
  }) {
    final cleanPhone = phone.trim().isEmpty ? '+244 923 000 000' : phone.trim();
    final key = _phoneKey(cleanPhone);
    final accounts = _readAccounts();
    final record = accounts[key];
    final storedName = record is Map<String, dynamic>
        ? record['name'] as String? ?? ''
        : '';
    final storeId = record is Map<String, dynamic>
        ? record['storeId'] as String?
        : null;
    final store = _ownStore(storeId);

    if (record == null) {
      accounts[key] = {'name': '', 'storeId': null};
      _writeAccounts(accounts);
    }
    if (remember) _rememberEntry(method, cleanPhone);

    _commit(
      AuthState(
        session: AuthSession(
          name: storedName,
          phone: cleanPhone,
          method: method,
          accountKey: key,
          storeId: store?.id,
          storeName: store?.name,
          storeStatus: store == null ? StoreStatus.none : StoreStatus.active,
          activeMode: role == AuthRole.vendedor && store != null
              ? AppMode.vendedor
              : AppMode.comprador,
        ),
      ),
    );
  }

  void signup({
    required String name,
    required String phone,
    required AuthRole role,
  }) {
    final cleanName = name.trim().isEmpty ? 'Nova conta' : name.trim();
    final cleanPhone = phone.trim().isEmpty ? '+244 923 000 000' : phone.trim();
    final key = _phoneKey(cleanPhone);
    final accounts = _readAccounts();
    accounts[key] = {'name': cleanName, 'storeId': null};
    _writeAccounts(accounts);

    _commit(
      AuthState(
        session: AuthSession(
          name: cleanName,
          phone: cleanPhone,
          accountKey: key,
          activeMode: AppMode.comprador,
        ),
      ),
    );
  }

  /// Switches the surface. Returns false when the account has no active store
  /// and the caller asked for the seller mode.
  bool switchMode(AppMode mode) {
    final session = state.session;
    if (session == null) return false;
    if (mode == AppMode.vendedor && !session.canSell) return false;
    if (session.activeMode == mode) return true;
    _commit(AuthState(session: session.copyWith(activeMode: mode)));
    return true;
  }

  /// Creates the account's own storefront. The store is usable immediately and
  /// its products are published under this identity, never under a seeded one.
  bool createStore({
    required String name,
    String bio = '',
    String location = 'Luanda',
    String coverAsset = '',
  }) {
    final session = state.session;
    if (session == null) return false;
    final cleanName = name.trim().isEmpty
        ? '${session.name} Studio'.trim()
        : name.trim();
    if (cleanName.isEmpty) return false;
    final id = 'store-${DateTime.now().microsecondsSinceEpoch}';
    final handle = '@${_slug(cleanName)}';
    final store = Store(
      id: id,
      name: cleanName,
      handle: handle,
      bio: bio.trim(),
      coverAsset: coverAsset,
      colorHex: '#14503B',
      rating: 0,
      reviewCount: 0,
      followers: 0,
      location: location.trim().isEmpty ? 'Luanda' : location.trim(),
      deliveryFee: 1500,
      verified: false,
    );
    ref.read(storesProvider.notifier).add(store);
    _rememberStore(session.resolvedAccountKey, id);
    _commit(
      AuthState(
        session: session.copyWith(
          storeId: id,
          storeName: cleanName,
          storeStatus: StoreStatus.active,
          activeMode: AppMode.vendedor,
          storeOpen: true,
        ),
      ),
    );
    return true;
  }

  /// Edits the storefront shown to buyers (name, bio, location, cover).
  bool updateStore({
    String? name,
    String? bio,
    String? location,
    String? coverAsset,
  }) {
    final session = state.session;
    if (session == null || !session.hasStore) return false;
    final current = _ownStore(session.storeId);
    if (current == null) return false;
    final cleanName = (name ?? current.name).trim();
    if (cleanName.isEmpty) return false;
    final updated = current.copyWith(
      name: cleanName,
      bio: bio?.trim(),
      location: location == null || location.trim().isEmpty
          ? null
          : location.trim(),
      coverAsset: coverAsset,
    );
    ref.read(storesProvider.notifier).update(updated);
    _commit(AuthState(session: session.copyWith(storeName: cleanName)));
    return true;
  }

  bool updateStoreName(String name) => updateStore(name: name);

  /// Opens or closes the store. Closing hides the products from the buyer side
  /// without deleting anything.
  bool setStoreOpen(bool open) {
    final session = state.session;
    if (session == null || !session.hasStore) return false;
    _commit(AuthState(session: session.copyWith(storeOpen: open)));
    return true;
  }

  void continueAsGuest() => _commit(const AuthState(guest: true));

  void logout() => _commit(const AuthState());

  String _slug(String input) {
    const map = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
    };
    var value = input.toLowerCase().trim();
    for (final entry in map.entries) {
      value = value.replaceAll(entry.key, entry.value);
    }
    value = value.replaceAll(RegExp(r'[^a-z0-9]+'), '');
    return value.isEmpty ? 'loja' : value;
  }
}

final authProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The last entry method, exposed for the entry screen chip.
final lastAuthMethodProvider = Provider<AuthMethod?>((ref) {
  final raw = ref.watch(sharedPreferencesProvider).getString(_lastMethodKey);
  for (final method in AuthMethod.values) {
    if (method.name == raw) return method;
  }
  return null;
});

/// The phone of the last account used here, used to prefill the phone sheet.
final lastAuthPhoneProvider = Provider<String?>(
  (ref) => ref.watch(sharedPreferencesProvider).getString(_lastPhoneKey),
);

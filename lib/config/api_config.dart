class ApiConfig {
  // Base URLs
  // Use 10.0.2.2:5000 for Android emulator, localhost:5000 for web/desktop
  // static const String BASE_URL = 'https://mobile.developzone.tech'; // 'http://192.168.100.250:5000'; // 'http://148.230.90.86:5010';
  static const String BASE_URL = 'https://api.userg.sa';
  static const String API_BASE_URL = '$BASE_URL/api';
  static const String SOCKET_URL = BASE_URL;
  
  // Request timeouts
  static const Duration CONNECT_TIMEOUT = Duration(seconds: 30);
  static const Duration RECEIVE_TIMEOUT = Duration(seconds: 30);
  static const Duration SEND_TIMEOUT = Duration(seconds: 30);
  
  // Pagination
  static const int DEFAULT_PAGE_SIZE = 20;
  static const int MAX_PAGE_SIZE = 50;
}

class Auth {
  static const String LOGIN = '${ApiConfig.API_BASE_URL}/user/auth/login';
  static const String SIGNUP = '${ApiConfig.API_BASE_URL}/user/auth/signup';
  static const String REFRESH = '${ApiConfig.API_BASE_URL}/user/auth/refresh';
  static const String LOGOUT = '${ApiConfig.API_BASE_URL}/user/auth/logout';
}

class User {
  // Prefer non-mobile routes when available (these exist in user_bp)
  static const String PROFILE = '${ApiConfig.API_BASE_URL}/user/profile';
  static const String WALLET = '${ApiConfig.API_BASE_URL}/user/wallet';
  static const String ORDERS = '${ApiConfig.API_BASE_URL}/user/orders';
  static const String FAVORITES = '${ApiConfig.API_BASE_URL}/user/favorites';
  static const String NOTIFICATIONS = '${ApiConfig.API_BASE_URL}/user/notifications';

  // Listings: web uses public `/api/ads` + `/api/ads/home` (see General / ads blueprint).
  static const String ADS_HOME = '${ApiConfig.API_BASE_URL}/ads/home';
  static const String ADS_PUBLIC = '${ApiConfig.API_BASE_URL}/ads';
  static const String SEARCH_ADVANCED = '${ApiConfig.API_BASE_URL}/user/search/advanced';

  // Chat (non-mobile)
  static const String CHAT_CONVERSATIONS = '${ApiConfig.API_BASE_URL}/user/chat/conversations';
  static const String CHATS = '${ApiConfig.API_BASE_URL}/user/chats';

  // Dashboard
  static const String DASHBOARD_STATS = '${ApiConfig.API_BASE_URL}/user/dashboard/stats';
}

class Trader {
  static const String DASHBOARD = '${ApiConfig.API_BASE_URL}/trader/dashboard';
  static const String PRODUCTS = '${ApiConfig.API_BASE_URL}/trader/products';
  static const String ORDERS = '${ApiConfig.API_BASE_URL}/trader/orders';
  static const String WALLET = '${ApiConfig.API_BASE_URL}/trader/wallet';
  static const String CHATS = '${ApiConfig.API_BASE_URL}/trader/chats';
  static const String ANALYTICS = '${ApiConfig.API_BASE_URL}/trader/reports/analytics';
}

class General {
  static const String APP_INFO = '${ApiConfig.API_BASE_URL}/app/info';
  /// Web-compatible app metadata (avoid `/mobile/config`).
  static const String CONFIG = '${ApiConfig.API_BASE_URL}/app/info';
  static const String CATEGORIES = '${ApiConfig.API_BASE_URL}/categories';
  static const String PLATFORMS = '${ApiConfig.API_BASE_URL}/platforms';
  static const String HEALTH = '${ApiConfig.BASE_URL}/health';
  static const String PUBLIC_ADS = '${ApiConfig.API_BASE_URL}/public/ads';
  static const String PUBLIC_SEARCH = '${ApiConfig.API_BASE_URL}/public/search';
}

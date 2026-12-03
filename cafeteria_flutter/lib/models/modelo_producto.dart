class Producto {
  // Atributos tipados principales basados en el diagrama
  String idProducto;
  String nombre;
  double precio;
  bool disponible;

  // Constructor de la clase
  Producto({
    required this.idProducto,
    required this.nombre,
    required this.precio,
    required this.disponible,
  });

  // Método requerido: aplicarDescuento que resta el descuento al precio actual
  void aplicarDescuento(double porcentaje) {
    if (porcentaje > 0 && porcentaje <= 100) {
      double descuento = precio * (porcentaje / 100);
      precio -= descuento;
    }
  }

  // Método adicional del diagrama de clases
  void actualizarDisponibilidad(bool estado) {
    disponible = estado;
  }
}







class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBtmnPcZNY_JBOkScMRQcDm_bJZaYFTSYA',
    appId: '1:611120973905:web:21c4dee65c15f93a2f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    authDomain: 'cafeteria-app-tese.firebaseapp.com',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    measurementId: 'G-PRVRP3LXY0',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1AqjIGT9ByoYfsJDKLEZTKrQuL_xg_4Y',
    appId: '1:611120973905:android:7ec48caba9d466322f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNjLErUR_Mcy7HdFEx4b0ailqu4Pz64Wo',
    appId: '1:611120973905:ios:f2206c08317ad7e82f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    iosBundleId: 'com.example.cafeteriaApp',
  );

static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1AqjIGT9ByoYfsJDKLEZTKrQuL_xg_4Y',
    appId: '1:611120973905:android:7ec48caba9d466322f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNjLErUR_Mcy7HdFEx4b0ailqu4Pz64Wo',
    appId: '1:611120973905:ios:f2206c08317ad7e82f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    iosBundleId: 'com.example.cafeteriaApp',
  );

static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1AqjIGT9ByoYfsJDKLEZTKrQuL_xg_4Y',
    appId: '1:611120973905:android:7ec48caba9d466322f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNjLErUR_Mcy7HdFEx4b0ailqu4Pz64Wo',
    appId: '1:611120973905:ios:f2206c08317ad7e82f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    iosBundleId: 'com.example.cafeteriaApp',
  );

static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1AqjIGT9ByoYfsJDKLEZTKrQuL_xg_4Y',
    appId: '1:611120973905:android:7ec48caba9d466322f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNjLErUR_Mcy7HdFEx4b0ailqu4Pz64Wo',
    appId: '1:611120973905:ios:f2206c08317ad7e82f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    iosBundleId: 'com.example.cafeteriaApp',
  );

static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1AqjIGT9ByoYfsJDKLEZTKrQuL_xg_4Y',
    appId: '1:611120973905:android:7ec48caba9d466322f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNjLErUR_Mcy7HdFEx4b0ailqu4Pz64Wo',
    appId: '1:611120973905:ios:f2206c08317ad7e82f1070',
    messagingSenderId: '611120973905',
    projectId: 'cafeteria-app-tese',
    storageBucket: 'cafeteria-app-tese.firebasestorage.app',
    iosBundleId: 'com.example.cafeteriaApp',
  );


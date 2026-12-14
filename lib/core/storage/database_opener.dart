// Opens the on-device database. Web uses IndexedDB, everything else a file in
// the app documents directory.
export 'database_opener_io.dart'
    if (dart.library.js_interop) 'database_opener_web.dart';

// import 'package:socket_io_client/socket_io_client.dart' as IO;

// class SocketService {
//   static IO.Socket? socket;

//   // Tambahkan optional callback untuk notifikasi
//   static void connect(String userEmail, {Function(dynamic)? onPenukaranVerified}) {
//     socket = IO.io('http://192.168.1.18:5000', <String, dynamic>{
//       'transports': ['websocket'],
//       'autoConnect': false,
//     });

//     socket!.connect();

//     socket!.onConnect((_) {
//       print('✅ Connected to socket');
//       socket!.emit('register', userEmail);
//     });

//     socket!.on('penukaran_verified', (data) {
//       print('🔔 Notifikasi diterima: $data');
//       if (onPenukaranVerified != null) {
//         onPenukaranVerified(data);
//       }
//     });

//     socket!.onDisconnect((_) => print('❌ Disconnected from socket'));
//   }

//   static void disconnect() {
//     socket?.disconnect();
//   }
// }

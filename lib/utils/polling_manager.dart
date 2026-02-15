// // Simple Polling Queue
// import 'dart:async';

// class PollingQueue {
//   static bool _isProcessing = false;
//   static Completer? _currentCompleter;
//   static final List<Future<int> Function()> _queue = [];

//   static Future<int> addToQueue(Future<int> Function() task) async {
//     _queue.add(task);
//     return await _processQueue();
//   }

//   static Future<int> _processQueue() async {
//     if (_isProcessing) {
//       // اگر در حال پردازش است، منتظر پایان آن بمان
//       return await _currentCompleter!.future;
//     }

//     _isProcessing = true;
//     _currentCompleter = Completer<int>();

//     while (_queue.isNotEmpty) {
//       final task = _queue.removeAt(0);
//       try {
//         final result = await task();
//         _currentCompleter!.complete(result);
//       } catch (e) {
//         _currentCompleter!.completeError(e);
//         print('❌ Polling task failed: $e');
//       }
//     }

//     _isProcessing = false;
//     return await _currentCompleter!.future;
//   }
// }
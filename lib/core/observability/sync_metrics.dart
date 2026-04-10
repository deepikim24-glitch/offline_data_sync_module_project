import 'package:flutter/foundation.dart';

class SyncMetrics extends ChangeNotifier {
  int syncSuccessCount = 0;
  int syncFailCount = 0;
  int pendingQueueSize = 0;

  void onSuccess() {
    syncSuccessCount++;
    notifyListeners();
  }

  void onFail() {
    syncFailCount++;
    notifyListeners();
  }

  void setPendingQueueSize(int size) {
    pendingQueueSize = size;
    notifyListeners();
  }
}

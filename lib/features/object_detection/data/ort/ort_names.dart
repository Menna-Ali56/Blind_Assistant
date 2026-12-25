/// Values from onnxruntime_c_api.h checked on v1.28.0 and v1.29.0
abstract final class OrtNames {
  static const String library = 'libonnxruntime.so';
  static const String baseSymbol = 'OrtGetApiBase';
  static const int apiVersion = 20;
  static const String logId = 'baseer';
  static const int logWarning = 2;
  static const int optimizeAll = 99;
  static const int arenaAllocator = 1;
  static const int memDefault = 0;
  static const int floatType = 1;
}

abstract final class OrtIndex {
  static const int getErrorMessage = 2;
  static const int createEnv = 3;
  static const int createSession = 7;
  static const int run = 9;
  static const int createSessionOptions = 10;
  static const int setGraphOptimization = 23;
  static const int setIntraOpThreads = 24;
  static const int getInputName = 36;
  static const int getOutputName = 37;
  static const int createTensor = 49;
  static const int getTensorData = 51;
  static const int getElementCount = 64;
  static const int getTypeAndShape = 65;
  static const int createCpuMemoryInfo = 69;
  static const int allocatorFree = 76;
  static const int getDefaultAllocator = 78;
  static const int releaseEnv = 92;
  static const int releaseStatus = 93;
  static const int releaseMemoryInfo = 94;
  static const int releaseSession = 95;
  static const int releaseValue = 96;
  static const int releaseTypeAndShape = 99;
  static const int releaseSessionOptions = 100;
}

const double minBarHeight = 12.0;
const double maxBarHeight = 58.0;
const double _dbFloor = -45.0; // 底噪阈值
const double _dbCeiling = 0.0;

/// 将 dB 值归一化到 [0.0, 1.0]
double normalizeDb(double db) {
  return ((db - _dbFloor) / (_dbCeiling - _dbFloor)).clamp(0.0, 1.0);
}

/// 将 dB 值映射到柱条高度 [12.0, 58.0]
double dbToHeight(double db) {
  final normalized = normalizeDb(db);
  return minBarHeight + (maxBarHeight - minBarHeight) * normalized;
}

/// EMA 平滑
double emaSmooth(double newValue, double previous, {double alpha = 0.3}) {
  return alpha * newValue + (1 - alpha) * previous;
}

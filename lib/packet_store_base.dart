import 'models.dart';

/// 数据包历史的持久化接口。
///
/// 只做三件事：落盘、按时间取最近 N 条、清空/回收。查询条件（来源、呼号、
/// 搜索）留给内存里的那套过滤，避免两套过滤逻辑各说各话。
abstract class PacketStore {
  /// 真正的数据库是否可用（Web 上为 false，退回纯内存）。
  bool get available;

  Future<void> init();

  Future<void> insert(Packet packet);

  /// 最近 [limit] 条，按时间倒序。
  Future<List<Packet>> recent({int limit = 300});

  /// 按时间范围取（导出/对比用）。
  Future<List<Packet>> between(DateTime from, DateTime to, {int limit = 5000});

  Future<int> count();

  Future<void> clear();

  /// 回收旧数据：超过 [keepDays] 天或总量超过 [maxRows] 的最旧记录。
  Future<void> prune({int keepDays = 30, int maxRows = 50000});

  Future<void> close();
}

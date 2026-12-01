import Foundation

/// 一小圈环形记录，用来回答「刚才那次回车到底走了哪条路」。
///
/// 只保留最近 12 条，通过控制通道的 `status.trace` 读出来。命中率不高的偶发问题
/// （例如「有时候回车只是把条目置顶、却没有复制」）没有它就只剩猜。
enum ClipboardTrace {
    private static let lock = NSLock()
    private static var entries: [[String: Any]] = []
    private static let limit = 12

    static func add(_ event: String, _ info: [String: Any] = [:]) {
        lock.lock()
        defer { lock.unlock() }
        var row = info
        row["event"] = event
        row["at"] = String(format: "%.2f", Date().timeIntervalSince1970)
        row["thread"] = Thread.isMainThread ? "main" : "bg"
        entries.append(row)
        if entries.count > limit {
            entries.removeFirst(entries.count - limit)
        }
    }

    static var snapshot: [[String: Any]] {
        lock.lock()
        defer { lock.unlock() }
        return entries
    }
}

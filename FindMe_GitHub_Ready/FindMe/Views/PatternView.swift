import SwiftUI
import SwiftData
import Charts

struct PatternView: View {
    private struct Frequency: Identifiable {
        let name: String
        let count: Int
        var id: String { name }
    }

    @Query(sort: \SearchRecord.startedAt, order: .reverse) private var records: [SearchRecord]
    private var found: [SearchRecord] { records.filter { $0.status == "발견 완료" } }

    private var byItem: [Frequency] {
        var counts: [String: Int] = [:]
        for record in records { counts[record.itemName, default: 0] += 1 }
        return counts.map { Frequency(name: $0.key, count: $0.value) }
            .sorted { ($0.count, $0.name) > ($1.count, $1.name) }
    }
    private var byPlace: [Frequency] {
        var counts: [String: Int] = [:]
        for record in found { counts[record.foundPlace, default: 0] += 1 }
        return counts.map { Frequency(name: $0.key, count: $0.value) }
            .sorted { ($0.count, $0.name) > ($1.count, $1.name) }
    }
    private var averageMinutes: Int? {
        let durations = found.compactMap { record -> Double? in
            guard let date = record.foundAt else { return nil }
            return max(0, date.timeIntervalSince(record.startedAt) / 60)
        }
        guard !durations.isEmpty else { return nil }
        return Int((durations.reduce(0, +) / Double(durations.count)).rounded())
    }

    var body: some View {
        List {
            Section("나의 분실 기록") {
                LabeledContent("전체 탐색", value: "\(records.count)회")
                LabeledContent("발견 완료", value: "\(found.count)회")
                LabeledContent("진행 중·일시정지", value: "\(records.count - found.count)회")
                if let averageMinutes {
                    LabeledContent("평균 탐색 소요 시간", value: "약 \(averageMinutes)분")
                }
            }
            Section("자주 잃어버린 물건") {
                if byItem.isEmpty {
                    Text("탐색을 시작하면 그래프가 표시돼요.").foregroundStyle(.secondary)
                } else {
                    Chart(Array(byItem.prefix(5))) { entry in
                        BarMark(x: .value("횟수", entry.count), y: .value("물건", entry.name))
                            .foregroundStyle(.blue.gradient)
                            .annotation(position: .trailing) { Text("\(entry.count)").font(.caption2) }
                    }
                    .frame(height: CGFloat(max(160, min(320, byItem.count * 48))))
                }
            }
            Section("자주 발견한 장소") {
                if byPlace.isEmpty {
                    Text("발견 장소를 저장하면 그래프가 표시돼요.").foregroundStyle(.secondary)
                } else {
                    Chart(Array(byPlace.prefix(5))) { entry in
                        BarMark(x: .value("횟수", entry.count), y: .value("장소", entry.name))
                            .foregroundStyle(.green.gradient)
                            .annotation(position: .trailing) { Text("\(entry.count)").font(.caption2) }
                    }
                    .frame(height: CGFloat(max(160, min(320, byPlace.count * 48))))
                }
            }
            Section("예방 습관") {
                Text("이어폰·지갑·열쇠처럼 자주 쓰는 물건은 고정된 보관 장소를 정해 보세요.")
                if let top = byPlace.first, top.count >= 2 {
                    Text("\(top.name)에서 \(top.count)회 발견했어요. 다음 탐색에서 먼저 확인할 수 있어요.")
                }
                Text("이 통계는 저장된 기록의 단순 집계이며, 실제 분실 확률을 예측하지는 않아요.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("분실 패턴 통계")
    }
}

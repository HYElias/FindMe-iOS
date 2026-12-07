import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \SearchRecord.startedAt, order: .reverse) private var records: [SearchRecord]

    var body: some View {
        List {
            if records.isEmpty {
                Text("탐색 기록이 쌓이면 여기에 표시돼요.").foregroundStyle(.secondary)
            }
            ForEach(records) { record in
                NavigationLink { CandidateView(record: record) } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(record.itemName).font(.headline)
                        Text(record.status == "발견 완료" ? "발견: \(record.foundPlace)" : record.status)
                            .foregroundStyle(.secondary)
                        Text(record.startedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("탐색 기록")
    }
}

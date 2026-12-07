import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \SearchRecord.startedAt, order: .reverse) private var records: [SearchRecord]
    @Query(sort: \SavedItem.createdAt, order: .reverse) private var savedItems: [SavedItem]
    @State private var itemName = ""
    @State private var showInterview = false

    private var cleanName: String { itemName.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var active: [SearchRecord] { records.filter { $0.status != "발견 완료" } }

    var body: some View {
        List {
            Section {
                Text("무엇을 잃어버리셨나요?").font(.title2.bold())
                TextField("예: 무선 이어폰", text: $itemName)
                    .textInputAutocapitalization(.never)
                Button {
                    showInterview = true
                } label: {
                    Label("기억 복원 인터뷰 시작", systemImage: "magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(cleanName.isEmpty)
            } header: { Text("FindMe") } footer: {
                Text("등록하지 않은 물건도 즉시 탐색할 수 있어요. 추천 장소는 위치 추적 결과가 아닙니다.")
            }

            if !savedItems.isEmpty {
                Section("등록한 물건으로 빠르게 시작") {
                    ForEach(savedItems.prefix(4)) { saved in
                        NavigationLink { InterviewView(itemName: saved.name) } label: {
                            HStack {
                                Image(systemName: "shippingbox").foregroundStyle(.blue)
                                VStack(alignment: .leading) {
                                    Text(saved.name).font(.headline)
                                    if !saved.usualPlace.isEmpty {
                                        Text("평소 장소: \(saved.usualPlace)")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Section("진행 중인 탐색 · 이어하기") {
                if active.isEmpty {
                    Text("아직 진행 중인 탐색이 없어요.").foregroundStyle(.secondary)
                }
                ForEach(active.prefix(5)) { record in
                    NavigationLink { CandidateView(record: record) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.itemName).font(.headline)
                            Text(record.status).foregroundStyle(.secondary).font(.caption)
                        }
                    }
                }
            }

            Section("최근 기록") {
                ForEach(records.prefix(4)) { record in
                    NavigationLink { CandidateView(record: record) } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.itemName)
                            Text("\(record.status) · \(record.startedAt.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("FindMe")
        .navigationDestination(isPresented: $showInterview) {
            InterviewView(itemName: cleanName)
        }
    }
}

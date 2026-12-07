import SwiftUI
import SwiftData

struct CandidateView: View {
    let record: SearchRecord
    @Environment(\.modelContext) private var modelContext

    @State private var candidates: [PlaceCandidate] = []
    @State private var foundPlace = ""
    @State private var showFoundForm = false
    @State private var showEditor = false
    @State private var editingID: UUID?
    @State private var placeName = ""
    @State private var placeNote = ""
    @State private var deletingID: UUID?
    @State private var showDeleteConfirmation = false
    @State private var showRetrySheet = false
    @State private var retryAnswer = ""
    @State private var showMessage = false
    @State private var message = ""

    private let customPriority = 150
    private let customReason = "사용자가 직접 추가한 장소예요."
    private var isFound: Bool { record.status == "발견 완료" }
    private var isPaused: Bool { record.status == "일시정지" }
    private var answers: [String] {
        [record.lastPlace, record.lastActivity, record.subsequentActivity, record.otherClue]
    }
    private var followUp: RetryEngine.FollowUp {
        RetryEngine.followUp(item: record.itemName, recordAnswers: answers, candidates: candidates)
    }
    private var orderedCandidates: [PlaceCandidate] {
        candidates.sorted {
            let leftChecked = $0.status != "미확인"
            let rightChecked = $1.status != "미확인"
            if leftChecked != rightChecked { return !leftChecked }
            return ($0.priority, $0.title) > ($1.priority, $1.title)
        }
    }
    private var allChecked: Bool {
        !candidates.isEmpty && candidates.allSatisfy { $0.status != "미확인" }
    }
    private var cleanPlaceName: String {
        placeName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var duplicatePlace: Bool {
        candidates.contains {
            $0.id != editingID &&
            $0.title.localizedCaseInsensitiveCompare(cleanPlaceName) == .orderedSame
        }
    }

    var body: some View {
        List {
            Section {
                Text("\(record.itemName) 탐색하기").font(.title2.bold())
                if isFound {
                    Label("발견 완료 · \(record.foundPlace)", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else if isPaused {
                    Label("일시정지 상태예요. 이어하기를 눌러주세요.", systemImage: "pause.circle")
                    Button("이어서 탐색") { changeStatus("탐색 중") }
                        .buttonStyle(.borderedProminent)
                } else {
                    Text("추천 장소는 위치 확정이 아니라 탐색 후보예요.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    HStack {
                        Button { beginAdding() } label: {
                            Label("장소 추가", systemImage: "plus.circle")
                        }
                        .buttonStyle(.bordered)
                        Button { changeStatus("일시정지") } label: {
                            Label("잠시 멈추기", systemImage: "pause")
                        }
                        .buttonStyle(.bordered)
                    }
                    Button("목록에 없는 장소에서 찾았어요") {
                        foundPlace = ""
                        showFoundForm = true
                    }
                }
                LabeledContent("미확인 장소", value: "\(candidates.filter { $0.status == "미확인" }.count)곳")
            }

            if !isFound && !isPaused && allChecked {
                Section("모든 후보를 확인했나요?") {
                    Label("찾지 못했다면 추가 질문을 통해 새 장소를 추천받으세요.",
                          systemImage: "arrow.triangle.2.circlepath")
                    Button("추가 질문하고 재추천") { showRetrySheet = true }
                        .buttonStyle(.borderedProminent)
                }
            }

            Section("탐색 장소 · 미확인 우선") {
                if candidates.isEmpty {
                    Text("추천 장소가 없어요. 직접 장소를 추가해 주세요.")
                        .foregroundStyle(.secondary)
                }
                ForEach(orderedCandidates) { candidate in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            Text(candidate.title).font(.headline)
                            Spacer()
                            Text(candidate.status).font(.caption).foregroundStyle(.secondary)
                        }
                        Text(candidate.reason).font(.subheadline).foregroundStyle(.secondary)
                        if !isFound && !isPaused {
                            HStack(spacing: 8) {
                                Button("없어요") { mark(candidate, as: "없음") }
                                    .buttonStyle(.bordered)
                                Button("찾았어요") {
                                    foundPlace = candidate.title
                                    showFoundForm = true
                                }
                                .buttonStyle(.borderedProminent)
                                Button("미확인") { mark(candidate, as: "미확인") }
                                    .buttonStyle(.bordered)
                            }
                            .font(.caption)
                            if candidate.priority == customPriority {
                                HStack(spacing: 20) {
                                    Button { beginEditing(candidate) } label: {
                                        Label("수정", systemImage: "pencil")
                                    }
                                    Button(role: .destructive) {
                                        deletingID = candidate.id
                                        showDeleteConfirmation = true
                                    } label: {
                                        Label("삭제", systemImage: "trash")
                                    }
                                }
                                .font(.subheadline)
                            }
                        }
                    }
                    .buttonStyle(.borderless)
                    .padding(.vertical, 5)
                }
            }

            if !isFound && !isPaused && !allChecked {
                Section {
                    Button("추가 단서가 떠올랐어요 · 재추천") { showRetrySheet = true }
                }
            }
        }
        .navigationTitle("탐색 장소")
        .onAppear { candidates = record.candidates }
        .navigationDestination(isPresented: $showFoundForm) {
            FoundView(record: record, suggestedPlace: foundPlace)
        }
        .sheet(isPresented: $showEditor) {
            NavigationStack {
                Form {
                    Section("장소 이름") {
                        TextField("예: 현관 신발장", text: $placeName)
                        if duplicatePlace && !cleanPlaceName.isEmpty {
                            Text("이미 있는 장소 이름이에요.")
                                .font(.caption).foregroundStyle(.red)
                        }
                    }
                    Section("장소 메모 (선택)") {
                        TextField("왜 이 장소를 확인하나요?", text: $placeNote, axis: .vertical)
                            .lineLimit(2...4)
                    }
                }
                .navigationTitle(editingID == nil ? "장소 추가" : "장소 수정")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("취소") { showEditor = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("저장") { savePlace() }
                            .disabled(cleanPlaceName.isEmpty || duplicatePlace)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showRetrySheet) {
            NavigationStack {
                Form {
                    Section("추가 기억 복원") {
                        Text(followUp.question).font(.headline)
                        TextField("기억나는 행동이나 장소", text: $retryAnswer, axis: .vertical)
                            .lineLimit(3...6)
                        ForEach(followUp.examples, id: \.self) { example in
                            Button(example) { retryAnswer = example }
                        }
                    }
                    Section {
                        Text("이미 있는 후보와 중복되지 않는 장소만 추가해요. 모든 후보를 확인해도 실제 위치를 확정할 수는 없어요.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("추가 탐색")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("취소") { showRetrySheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("새 장소 추천") { addRetrySuggestions() }
                            .disabled(retryAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .confirmationDialog("직접 추가한 장소를 삭제할까요?", isPresented: $showDeleteConfirmation,
                            titleVisibility: .visible) {
            Button("삭제", role: .destructive) { deletePlace() }
            Button("취소", role: .cancel) { deletingID = nil }
        } message: {
            Text("이 장소의 확인 상태도 함께 삭제됩니다.")
        }
        .alert("안내", isPresented: $showMessage) {
            Button("확인", role: .cancel) { }
        } message: { Text(message) }
    }

    private func changeStatus(_ value: String) {
        let before = record.status
        record.status = value
        do { try modelContext.save() }
        catch { record.status = before; showError(error) }
    }
    private func beginAdding() {
        editingID = nil; placeName = ""; placeNote = ""; showEditor = true
    }
    private func beginEditing(_ place: PlaceCandidate) {
        guard place.priority == customPriority else { return }
        editingID = place.id
        placeName = place.title
        placeNote = place.reason == customReason ? "" : place.reason
        showEditor = true
    }
    private func savePlace() {
        guard !cleanPlaceName.isEmpty, !duplicatePlace else { return }
        var new = candidates
        let note = placeNote.trimmingCharacters(in: .whitespacesAndNewlines)
        if let id = editingID {
            guard let i = new.firstIndex(where: { $0.id == id && $0.priority == customPriority }) else { return }
            new[i].title = cleanPlaceName
            new[i].reason = note.isEmpty ? customReason : note
        } else {
            new.append(PlaceCandidate(title: cleanPlaceName,
                                      reason: note.isEmpty ? customReason : note,
                                      priority: customPriority))
        }
        if persist(new) { showEditor = false }
    }
    private func deletePlace() {
        guard let id = deletingID else { return }
        if persist(candidates.filter { !($0.id == id && $0.priority == customPriority) }) {
            deletingID = nil
        }
    }
    private func mark(_ candidate: PlaceCandidate, as value: String) {
        guard let i = candidates.firstIndex(where: { $0.id == candidate.id }) else { return }
        var new = candidates
        new[i].status = value
        _ = persist(new)
    }
    private func addRetrySuggestions() {
        let more = RetryEngine.recommend(item: record.itemName, answers: answers,
                                         addedClue: retryAnswer, existing: candidates)
        if more.isEmpty {
            showRetrySheet = false
            message = "현재 추가할 수 있는 후보를 모두 제안했어요. 직접 장소를 추가하거나 마지막 방문 장소에 문의해 보세요."
            showMessage = true
            return
        }
        if persist(candidates + more) {
            retryAnswer = ""
            showRetrySheet = false
        }
    }
    @discardableResult
    private func persist(_ updated: [PlaceCandidate]) -> Bool {
        let before = record.candidates
        record.candidates = updated
        do {
            try modelContext.save()
            candidates = updated
            return true
        } catch {
            record.candidates = before
            candidates = before
            showError(error)
            return false
        }
    }
    private func showError(_ error: Error) {
        message = "저장하지 못했어요: \(error.localizedDescription)"
        showMessage = true
    }
}

import SwiftUI
import SwiftData

struct FoundView: View {
    let record: SearchRecord
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var place: String
    @State private var note = ""
    @State private var showError = false

    init(record: SearchRecord, suggestedPlace: String) {
        self.record = record
        _place = State(initialValue: suggestedPlace)
    }

    var body: some View {
        Form {
            Section("물건을 찾았어요!") {
                Text("발견 장소를 기록하면 다음 추천에서 활용해요.")
                TextField("발견 장소 (필수)", text: $place)
                TextField("당시 상황 (선택)", text: $note, axis: .vertical)
                    .lineLimit(2...4)
            }
            Button("발견 결과 저장") { saveFound() }
                .disabled(place.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .navigationTitle("발견 기록")
        .alert("기록을 저장하지 못했어요", isPresented: $showError) {
            Button("확인", role: .cancel) { }
        }
    }

    private func saveFound() {
        let old = (record.foundPlace, record.foundNote, record.foundAt, record.status, record.candidates)
        let clean = place.trimmingCharacters(in: .whitespacesAndNewlines)
        record.foundPlace = clean
        record.foundNote = note
        record.foundAt = Date()
        record.status = "발견 완료"
        var updated = record.candidates
        if let i = updated.firstIndex(where: { $0.title == clean }) {
            updated[i].status = "발견"
            record.candidates = updated
        }
        do {
            try modelContext.save()
            dismiss()
        } catch {
            record.foundPlace = old.0
            record.foundNote = old.1
            record.foundAt = old.2
            record.status = old.3
            record.candidates = old.4
            showError = true
        }
    }
}

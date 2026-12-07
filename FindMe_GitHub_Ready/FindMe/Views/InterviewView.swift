import SwiftUI
import SwiftData

struct InterviewView: View {
    let itemName: String
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SearchRecord.startedAt, order: .reverse)
    private var history: [SearchRecord]

    @Query private var savedItems: [SavedItem]

    @State private var step = 0
    @State private var answers = ["", "", "", ""]
    @State private var result: SearchRecord?
    @State private var showResults = false
    @State private var showSaveError = false

    private var currentQuestion: AdaptiveQuestionEngine.Question {
        AdaptiveQuestionEngine.question(item: itemName, step: step, answers: answers)
    }

    private var isCurrentAnswerEmpty: Bool {
        answers[step].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Label(AdaptiveQuestionEngine.kind(for: itemName).rawValue,
                          systemImage: "sparkle.magnifyingglass")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.blue)
                    Spacer()
                    Text("질문 \(step + 1) / 4")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: Double(step + 1), total: 4)

                Text(currentQuestion.title)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)

                Text(currentQuestion.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextEditor(text: $answers[step])
                    .frame(minHeight: 130)
                    .padding(8)
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.4)))
                    .accessibilityLabel("현재 질문의 답변")

                Text("입력 예시 · 눌러서 채우기")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                ForEach(currentQuestion.examples, id: \.self) { example in
                    Button {
                        answers[step] = example
                    } label: {
                        HStack(alignment: .top) {
                            Image(systemName: "text.bubble")
                            Text(example)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.bordered)
                }

                Button("잘 모르겠어요") {
                    answers[step] = "기억나지 않음"
                }
                .font(.footnote)

                HStack(spacing: 12) {
                    if step > 0 {
                        Button("이전 질문") { step -= 1 }
                            .buttonStyle(.bordered)
                    }
                    Button(step == 3 ? "장소 추천받기" : "다음 질문") {
                        if step < 3 {
                            step += 1
                        } else {
                            createSearch()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .disabled(isCurrentAnswerEmpty)
                }
                .padding(.top, 8)
            }
            .padding()
        }
        .navigationTitle("맞춤 기억 인터뷰")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResults) {
            if let result {
                CandidateView(record: result)
            }
        }
        .alert("탐색 기록을 저장하지 못했어요", isPresented: $showSaveError) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("저장 공간과 앱 상태를 확인한 뒤 다시 시도해 주세요.")
        }
    }

    private func createSearch() {
        let suggestions = RecommendationEngine.makeCandidates(
            item: itemName, answers: answers, history: history, savedItems: savedItems)
        let newRecord = SearchRecord(
            itemName: itemName, lastPlace: answers[0],
            lastActivity: answers[1], subsequentActivity: answers[2],
            otherClue: answers[3], candidates: suggestions)
        modelContext.insert(newRecord)
        do {
            try modelContext.save()
            result = newRecord
            showResults = true
        } catch {
            modelContext.delete(newRecord)
            showSaveError = true
        }
    }
}

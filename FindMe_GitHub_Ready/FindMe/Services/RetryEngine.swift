import Foundation

// 네트워크 없이 동작하는 추가 질문 / 탐색 후보 생성기.
// 추천은 위치 추적이나 발견 확률 예측이 아닌 규칙 기반 우선순위입니다.
enum RetryEngine {
    struct FollowUp {
        let question: String
        let examples: [String]
    }

    static func followUp(item: String, recordAnswers: [String], candidates: [PlaceCandidate]) -> FollowUp {
        let combined = recordAnswers.joined(separator: " ").lowercased()
        let hadRetry = candidates.contains { $0.reason.hasPrefix("추가 탐색") }
        if combined.contains("침대") || combined.contains("잠") || combined.contains("이불") {
            return hadRetry
                ? FollowUp(question: "침구나 세탁물을 옮긴 곳이 더 있을까요?", examples: ["세탁물 바구니로 옮겼어.", "이불을 털어서 바닥에 떨어졌을 수도 있어."])
                : FollowUp(question: "잠자리에서 일어난 뒤 이불이나 옷을 어떻게 정리했나요?", examples: ["이불을 정리하고 후드티를 빨래통에 넣었어.", "이불을 정리하지 않고 바로 외출했어."])
        }
        if combined.contains("버스") || combined.contains("지하철") || combined.contains("택시") {
            return FollowUp(question: "교통수단에서 내린 후 들른 곳이나 가방을 연 곳이 있나요?", examples: ["정류장에서 가방을 열어봤어.", "학교 강의실에 바로 들어갔어."])
        }
        if combined.contains("카페") || combined.contains("결제") || combined.contains("식당") {
            return FollowUp(question: "마지막 결제 후에 물건을 넣거나 짐을 옮긴 곳이 있나요?", examples: ["결제 후 외투 주머니에 넣었어.", "의자 아래에 가방을 두었어."])
        }
        return FollowUp(question: "아직 확인하지 않은 행동이나 이동 장소가 더 생각나나요?", examples: ["현관에서 가방을 정리했어.", "책상 위 물건을 서랍으로 옮겼어."])
    }

    static func recommend(item: String, answers: [String], addedClue: String,
                          existing: [PlaceCandidate]) -> [PlaceCandidate] {
        let text = (answers.joined(separator: " ") + " " + addedClue).lowercased()
        let old = Set(existing.map { normalized($0.title) })
        var result: [PlaceCandidate] = []

        func append(_ title: String, _ detail: String, _ priority: Int) {
            guard !old.contains(normalized(title)),
                  !result.contains(where: { normalized($0.title) == normalized(title) }) else { return }
            result.append(PlaceCandidate(title: title, reason: "추가 탐색 · " + detail, priority: priority))
        }
        if any(text, ["침대", "잠", "이불", "베개"]) {
            append("이불 커버 안쪽", "침구를 정리하는 과정에 들어갔을 수 있어요.", 102)
            append("침대 아래 바닥", "침대에서 물건이 떨어졌을 가능성을 확인해요.", 95)
            append("침대와 벽 사이 좁은 틈", "손이 닿지 않는 틈을 살펴봐요.", 91)
        }
        if any(text, ["옷", "빨래", "후드", "세탁", "갈아입", "주머니"]) {
            append("빨래통 바닥", "갈아입은 옷과 함께 이동했을 수 있어요.", 105)
            append("외투 안감과 안주머니", "보통 주머니와 다른 작은 공간도 확인해요.", 101)
            append("세탁기 주변", "옷을 옮기면서 떨어졌을 수 있어요.", 90)
        }
        if any(text, ["가방", "백팩", "책가방"]) {
            append("가방 바닥과 안감 사이", "수납칸 아래로 미끄러졌을 수 있어요.", 103)
            append("가방 바깥 지퍼 주머니", "작은 물건을 무심코 넣었을 수 있어요.", 98)
        }
        if any(text, ["현관", "신발", "집에", "문"]) {
            append("현관 열쇠 보관함", "외출하거나 귀가하며 내려놓았을 수 있어요.", 99)
            append("현관 바닥과 신발 주변", "현관에서 짐을 정리했을 수 있어요.", 88)
        }
        if any(text, ["버스", "지하철", "학교", "강의실", "카페", "식당"]) {
            append("외출 당시 사용한 의자 밑", "앉거나 일어나는 과정에서 떨어질 수 있어요.", 97)
            append("마지막 방문 장소의 분실물 보관소", "외부에서 잃어버렸다면 문의해 보세요.", 86)
        }
        if any(text, ["책상", "서랍", "컴퓨터"]) {
            append("책상 아래 케이블 주변", "작은 소지품이 가려졌을 수 있어요.", 92)
            append("책상 뒤 벽 틈", "책상 뒤로 떨어졌을 가능성을 확인해요.", 90)
        }
        // 질문에 답을 적지 못해도 다른 후보를 순차적으로 제공.
        let fallback: [(String, String)] = [
            ("소파 쿠션 아래 깊은 틈", "평소 앉는 자리의 가려진 부분을 확인해요."),
            ("자주 쓰는 가방의 작은 포켓", "평소보다 작은 주머니도 확인해요."),
            ("침실 바닥 구석", "눈에 잘 띄지 않는 모서리를 살펴봐요."),
            ("세탁물 바구니 아래", "다른 물건 아래 깔렸을 수 있어요."),
            ("현관 수납함 안쪽", "외출할 때 잠시 내려놓았을 수 있어요."),
            ("책장 사이 빈 공간", "수납 중 틈에 놓였을 수 있어요."),
            ("최근 사용한 옷의 소매와 안쪽", "옷을 정리하는 과정에서 남았을 수 있어요."),
            ("최근 이동한 가방과 쇼핑백", "다른 짐에 옮겨 담았을 수 있어요."),
            ("최근 방문한 공간의 분실물 센터", "실내에서 찾지 못했다면 문의해 봐요.")
        ]
        for (place, reason) in fallback {
            if result.count >= 4 { break }
            append(place, reason, 65 - result.count)
        }
        return Array(result.sorted { $0.priority > $1.priority }.prefix(4))
    }

    private static func any(_ text: String, _ words: [String]) -> Bool {
        words.contains(where: text.contains)
    }
    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: " ", with: "")
    }
}

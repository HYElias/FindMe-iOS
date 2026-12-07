import Foundation

// iOS 17 / Xcode 15.2: 네트워크 연결 없이 동작하는 규칙 기반 맞춤 인터뷰.
// 질문은 현재 물건 종류와 이전 질문의 답변을 기준으로 매 단계 다시 생성합니다.
enum AdaptiveQuestionEngine {
    enum ItemKind: String {
        case earphones = "이어폰"
        case wallet = "지갑·카드"
        case keys = "열쇠"
        case phone = "휴대폰"
        case bag = "가방"
        case other = "일반 물건"
    }

    struct Question {
        let title: String
        let hint: String
        let examples: [String]
    }

    static func kind(for item: String) -> ItemKind {
        let s = item.lowercased()
        if contains(s, ["이어폰", "에어팟", "버즈", "airpods", "earbud"]) { return .earphones }
        if contains(s, ["지갑", "카드", "wallet", "교통카드", "학생증"]) { return .wallet }
        if contains(s, ["열쇠", "키링", "차키", "자동차 키", "집키", "키 카드", "key"]) { return .keys }
        if contains(s, ["휴대폰", "핸드폰", "스마트폰", "아이폰", "갤럭시", "phone"]) { return .phone }
        if contains(s, ["가방", "백팩", "핸드백", "크로스백", "bag"]) { return .bag }
        return .other
    }

    static func question(item: String, step: Int, answers: [String]) -> Question {
        let kind = kind(for: item)
        let previous = answers.prefix(max(0, min(step, answers.count))).joined(separator: " ").lowercased()

        if step == 0 {
            return Question(title: "\(item), 마지막으로 확인한 곳은 어디인가요?",
                            hint: "집, 학교, 버스 등 기억나는 장소를 적어주세요.",
                            examples: ["어젯밤 집 침대에서 봤어.", "학교 강의실에서 마지막으로 봤어."])
        }
        if step == 1 {
            switch kind {
            case .earphones:
                return Question(title: "마지막으로 이어폰을 어떻게 사용하거나 보관했나요?",
                                hint: "귀에 착용했는지, 케이스에 넣었는지 등 기억나는 대로 적어주세요.",
                                examples: ["이어폰을 끼고 음악을 듣다가 잠들었어.", "케이스에 넣고 가방에 뒀어."])
            case .wallet:
                return Question(title: "마지막으로 지갑이나 카드를 꺼낸 상황이 기억나나요?",
                                hint: "결제, 카드 태그, 신분증 제시 등을 떠올려 보세요.",
                                examples: ["편의점에서 카드로 결제했어.", "버스에서 교통카드를 찍었어."])
            case .keys:
                return Question(title: "열쇠를 마지막으로 사용한 순간이 언제인가요?",
                                hint: "문을 열거나 잠근 순간, 차량 이용 등을 떠올려 보세요.",
                                examples: ["집 문을 열고 들어왔어.", "차에서 내려 주차했어."])
            case .phone:
                return Question(title: "휴대폰으로 마지막으로 무엇을 했나요?",
                                hint: "통화, 충전, 영상 시청 등을 떠올려 보세요.",
                                examples: ["침대에서 영상 보다가 잠들었어.", "책상에서 충전했어."])
            case .bag:
                return Question(title: "가방을 마지막으로 내려놓거나 멘 곳이 어디인가요?",
                                hint: "의자, 보관함, 교통수단 등을 떠올려 보세요.",
                                examples: ["카페 의자에 잠시 뒀어.", "버스에서 가방을 메고 있었어."])
            case .other:
                return Question(title: "그때 물건을 어떻게 사용하고 있었나요?",
                                hint: "사용하던 행동이나 내려놓은 상황을 적어주세요.",
                                examples: ["책상에서 사용하다가 내려놨어.", "주머니에 넣었던 것 같아."])
            }
        }
        if step == 2 {
            if contains(previous, ["침대", "잠", "이불", "베개"]) {
                return Question(title: "잠자리에서 일어난 뒤 무엇을 했나요?",
                                hint: "이불 정리, 옷 갈아입기, 다른 방으로 이동 등을 떠올려 보세요.",
                                examples: ["일어나서 옷을 갈아입었어.", "이불을 정리하고 거실로 갔어."])
            }
            if contains(previous, ["버스", "지하철", "택시", "기차", "정류장"]) {
                return Question(title: "교통수단에서 내린 뒤 어디로 이동했나요?",
                                hint: "하차하면서 물건을 만졌는지도 기억해 보세요.",
                                examples: ["버스에서 내려 학교로 갔어.", "내릴 때 주머니를 확인하지 않았어."])
            }
            if contains(previous, ["카페", "식당", "편의점", "결제", "마트"]) {
                return Question(title: "그 장소를 나온 뒤 어떤 행동을 했나요?",
                                hint: "계산 후 물건을 넣은 곳, 다음 이동 장소 등을 떠올려 보세요.",
                                examples: ["결제하고 지갑을 가방에 넣었어.", "가게를 나와 바로 집에 갔어."])
            }
            return Question(title: "그 후에는 어디로 이동하거나 어떤 행동을 했나요?",
                            hint: "이동한 경로나 물건을 정리한 행동을 적어주세요.",
                            examples: ["옷을 갈아입고 가방을 챙겼어.", "집에 돌아와 책상에 앉았어."])
        }

        // 네 번째 질문은 물건 종류와 앞선 단서를 모두 활용합니다.
        if contains(previous, ["갈아입", "주머니", "후드", "외투"]) {
            return Question(title: "그때 입었던 옷이나 주머니를 확인했나요?",
                            hint: "후드티·바지·외투·빨래통 중 의심되는 곳을 적어주세요.",
                            examples: ["후드티 주머니는 아직 안 봤어.", "갈아입은 옷을 빨래통에 넣었어."])
        }
        if contains(previous, ["가방", "백팩"]) {
            return Question(title: "가방의 어느 칸에 넣었을 가능성이 있나요?",
                            hint: "작은 주머니나 안쪽 수납칸도 생각해 보세요.",
                            examples: ["가방 안쪽 지퍼 주머니일 수도 있어.", "가방을 책상 옆에 뒀어."])
        }
        switch kind {
        case .earphones:
            return Question(title: "이어폰 케이스, 충전 장소, 옷 주머니 중 의심되는 곳이 있나요?",
                            hint: "아직 확인하지 않은 곳을 적어주세요.",
                            examples: ["충전 케이스는 책상에 있어.", "옷 주머니를 아직 안 봤어."])
        case .wallet:
            return Question(title: "결제 후 지갑을 어느 곳에 넣었을까요?",
                            hint: "가방, 외투, 바지 주머니 등을 떠올려 보세요.",
                            examples: ["바지 뒷주머니에 넣었던 것 같아.", "가방 앞쪽 주머니일 수 있어."])
        case .keys:
            return Question(title: "집에 들어온 뒤 열쇠를 둔 곳이 있을까요?",
                            hint: "현관, 신발장, 가방, 주머니 등을 떠올려 보세요.",
                            examples: ["현관 신발장에 놓는 습관이 있어.", "외투 주머니에 넣은 것 같아."])
        case .phone:
            return Question(title: "휴대폰을 충전하거나 다른 물건 옆에 두었나요?",
                            hint: "충전기, 침대, 소파, 책상 등을 확인해 보세요.",
                            examples: ["충전기를 책상에 연결했어.", "소파에서 휴대폰을 사용했어."])
        case .bag:
            return Question(title: "가방을 잠시 내려놓은 장소가 더 있었나요?",
                            hint: "의자, 차 안, 학교 사물함 등을 생각해 보세요.",
                            examples: ["학교 사물함에 뒀을 수 있어.", "차 뒷좌석에 올려놨었어."])
        case .other:
            return Question(title: "추가로 기억나는 단서나 아직 확인하지 않은 장소가 있나요?",
                            hint: "정확히 기억나지 않아도 괜찮아요.",
                            examples: ["책상 서랍을 아직 안 열어봤어.", "가방을 사용했어."])
        }
    }

    private static func contains(_ text: String, _ keywords: [String]) -> Bool {
        keywords.contains { text.contains($0) }
    }
}

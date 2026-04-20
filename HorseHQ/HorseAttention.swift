import Foundation

struct HorseAttentionSummary {
    let level: AttentionLevel
    let text: String
    let score: Int
}

enum AttentionLevel {
    case urgent
    case watch
    case clear

    var sortPriority: Int {
        switch self {
        case .urgent: return 0
        case .watch: return 1
        case .clear: return 2
        }
    }
}

extension Horse {
    func attentionSummary(referenceDate now: Date = .now) -> HorseAttentionSummary {
        let calendar = Calendar.current
        let careSoonCutoff = calendar.date(byAdding: .day, value: 7, to: now) ?? now
        let docsSoonCutoff = calendar.date(byAdding: .day, value: 30, to: now) ?? now
        let eventsSoonCutoff = calendar.date(byAdding: .day, value: 7, to: now) ?? now

        let overdueCare = care.filter { ($0.nextDue ?? .distantFuture) < now }.count
        let careDueSoon = care.filter {
            guard let nextDue = $0.nextDue else { return false }
            return nextDue >= now && nextDue <= careSoonCutoff
        }.count

        let expiredDocs = documents.filter { ($0.expiryDate ?? .distantFuture) < now }.count
        let docsExpiringSoon = documents.filter {
            guard let expiry = $0.expiryDate else { return false }
            return expiry >= now && expiry <= docsSoonCutoff
        }.count

        let upcomingEvents = events.filter {
            $0.startDate >= now && $0.startDate <= eventsSoonCutoff
        }.count

        if overdueCare > 0 || expiredDocs > 0 {
            let text: String
            if overdueCare >= expiredDocs, overdueCare > 0 {
                text = overdueCare == 1 ? "1 overdue care item" : "\(overdueCare) overdue care items"
            } else {
                text = expiredDocs == 1 ? "1 expired document" : "\(expiredDocs) expired documents"
            }
            return HorseAttentionSummary(
                level: .urgent,
                text: text,
                score: overdueCare * 3 + expiredDocs * 3 + careDueSoon + docsExpiringSoon + upcomingEvents
            )
        }

        if careDueSoon > 0 || docsExpiringSoon > 0 || upcomingEvents > 0 {
            let text: String
            if careDueSoon >= docsExpiringSoon, careDueSoon >= upcomingEvents, careDueSoon > 0 {
                text = careDueSoon == 1 ? "1 care item due soon" : "\(careDueSoon) care items due soon"
            } else if docsExpiringSoon >= upcomingEvents, docsExpiringSoon > 0 {
                text = docsExpiringSoon == 1 ? "1 document expiring soon" : "\(docsExpiringSoon) documents expiring soon"
            } else {
                text = upcomingEvents == 1 ? "1 event this week" : "\(upcomingEvents) events this week"
            }
            return HorseAttentionSummary(
                level: .watch,
                text: text,
                score: careDueSoon * 2 + docsExpiringSoon * 2 + upcomingEvents
            )
        }

        return HorseAttentionSummary(level: .clear, text: "Everything looks up to date", score: 0)
    }
}

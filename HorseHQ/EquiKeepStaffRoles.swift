import Foundation

enum EquiKeepStaffRole: String, CaseIterable, Identifiable {
    case owner = "Owner"
    case manager = "Barn Manager"
    case trainer = "Trainer"
    case groom = "Groom"
    case veterinarian = "Veterinarian"
    case farrier = "Farrier"
    case bookkeeper = "Bookkeeper"

    var id: String { rawValue }

    var permissionSummary: String {
        switch self {
        case .owner:
            return "Full barn, staff, billing and records access"
        case .manager:
            return "Schedules, horses, staff, tasks and records"
        case .trainer:
            return "Schedules, horses, notes, tasks and training records"
        case .groom:
            return "Daily schedules, horse care, notes and tasks"
        case .veterinarian:
            return "Horse health and shared care records"
        case .farrier:
            return "Horse farrier records and assigned schedules"
        case .bookkeeper:
            return "Clients, invoices and billing records"
        }
    }

    static func fromStoredRole(_ value: String) -> EquiKeepStaffRole {
        EquiKeepStaffRole(rawValue: value) ?? .groom
    }
}

extension StaffMember {
    var equiKeepRole: EquiKeepStaffRole {
        get { EquiKeepStaffRole.fromStoredRole(role) }
        set { role = newValue.rawValue }
    }

    var permissionSummary: String {
        equiKeepRole.permissionSummary
    }
}

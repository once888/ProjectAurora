import Foundation

extension AnyCodable {
    var stringValue: String? {
        switch value {
        case .string(let string):
            return string
        case .int(let int):
            return String(int)
        case .double(let double):
            return String(double)
        case .bool(let bool):
            return bool ? "true" : "false"
        case .date(let date):
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.string(from: date)
        }
    }

    var intValue: Int? {
        switch value {
        case .int(let int):
            return int
        case .double(let double):
            return Int(double)
        case .string(let string):
            return Int(string)
        default:
            return nil
        }
    }

    var doubleValue: Double? {
        switch value {
        case .double(let double):
            return double
        case .int(let int):
            return Double(int)
        case .string(let string):
            return Double(string)
        default:
            return nil
        }
    }

    var boolValue: Bool? {
        switch value {
        case .bool(let bool):
            return bool
        case .string(let string):
            return (string as NSString).boolValue
        case .int(let int):
            return int != 0
        case .double(let double):
            return double != 0
        default:
            return nil
        }
    }
}

import Foundation

/**
 Compares two readings of a record property by property.

 Exports round coordinates to five decimal places, so properties that differ are compared
 again through their JSON encodings, with every number rounded to that precision.
 */
enum RecordComparison {
  private static let decimalPlaces = 5.0

  /// The names of the top-level properties whose values differ, in declaration order.
  static func differingProperties<R>(_ first: R, _ second: R) -> [String] {
    zip(Mirror(reflecting: first).children, Mirror(reflecting: second).children)
      .filter { !areEqual($0.value, $1.value) }
      .compactMap(\.0.label)
  }

  private static func areEqual(_ first: Any, _ second: Any) -> Bool {
    if let first = first as? AnyHashable, let second = second as? AnyHashable, first == second {
      return true
    }
    guard let first = roundedEncoding(of: first), let second = roundedEncoding(of: second) else {
      return false
    }
    return first == second
  }

  private static func roundedEncoding(of value: Any) -> AnyHashable? {
    guard let value = value as? any Encodable,
      let data = try? JSONEncoder().encode(value),
      let object = try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    else { return nil }
    return rounded(object)
  }

  /// The value with every number rounded, as a hashable tree of dictionaries and arrays.
  private static func rounded(_ value: Any) -> AnyHashable? {
    switch value {
      case let number as NSNumber:
        let scale = pow(10, decimalPlaces)
        return AnyHashable((number.doubleValue * scale).rounded() / scale)
      case let dictionary as [String: Any]:
        return AnyHashable(dictionary.compactMapValues(rounded))
      case let array as [Any]:
        return AnyHashable(array.compactMap(rounded))
      case let hashable as AnyHashable:
        return hashable
      default:
        return nil
    }
  }
}

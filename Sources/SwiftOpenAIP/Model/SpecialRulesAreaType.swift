/// The purpose of a special rules area.
public enum SpecialRulesAreaType: Int, Sendable, Codable, CaseIterable {

  /// A zone protecting nature, such as a national park or wildlife reserve.
  case environmentalProtectionZone = 0

  /// A zone restricted for military use.
  case militaryRestrictionZone = 1

  /// A zone set aside for some other special use.
  case specialUseZone = 2
}

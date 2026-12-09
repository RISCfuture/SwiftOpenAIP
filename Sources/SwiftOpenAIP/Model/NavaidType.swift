/// A kind of navigation aid. The raw value is OpenAIP's code.
public enum NavaidType: Int, Sendable, Codable, CaseIterable {

  /// Distance measuring equipment.
  case DME = 0

  /// A tactical air navigation beacon.
  case TACAN = 1

  /// A non-directional beacon.
  case NDB = 2

  /// A VHF omnidirectional range.
  case VOR = 3

  /// A VOR collocated with DME.
  case VOR_DME = 4

  /// A VOR collocated with TACAN.
  case VORTAC = 5

  /// A Doppler VOR.
  case DVOR = 6

  /// A Doppler VOR collocated with DME.
  case DVOR_DME = 7

  /// A Doppler VOR collocated with TACAN.
  case DVORTAC = 8
}

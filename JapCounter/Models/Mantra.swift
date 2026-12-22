import Foundation

public struct Mantra: Identifiable, Codable, Equatable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var subtitle: String
    public var scriptText: String?
    public var isDefault: Bool
    public var isCustom: Bool
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        subtitle: String = "",
        scriptText: String? = nil,
        isDefault: Bool = false,
        isCustom: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.scriptText = scriptText
        self.isDefault = isDefault
        self.isCustom = isCustom
        self.createdAt = createdAt
    }

    /// Returns the mantra's Devanagari/native script if stored, or falls back to the built-in script for known defaults.
    public var displayScript: String? {
        if let explicit = scriptText?.trimmingCharacters(in: .whitespacesAndNewlines), !explicit.isEmpty {
            return explicit
        }
        return Self.builtInScriptsByID[id]
    }

    public static let defaultOmNamahShivayaID = UUID(uuidString: "11111111-1111-4111-8111-111111111101")!
    public static let defaultGayatriID = UUID(uuidString: "11111111-1111-4111-8111-111111111102")!
    public static let defaultMahaMrityunjayaID = UUID(uuidString: "11111111-1111-4111-8111-111111111103")!
    public static let defaultHareKrishnaID = UUID(uuidString: "11111111-1111-4111-8111-111111111104")!
    public static let defaultOmNamahBhagavateID = UUID(uuidString: "11111111-1111-4111-8111-111111111105")!
    public static let defaultCustomPlaceholderID = UUID(uuidString: "11111111-1111-4111-8111-111111111106")!

    public static let builtInScriptsByID: [UUID: String] = [
        defaultOmNamahShivayaID: "ॐ नमः शिवाय",
        defaultGayatriID: "ॐ भूर्भुवः स्वः · तत्सवितुर्वरेण्यम्",
        defaultMahaMrityunjayaID: "ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्",
        defaultHareKrishnaID: "हरे कृष्ण हरे कृष्ण · कृष्ण कृष्ण हरे हरे",
        defaultOmNamahBhagavateID: "ॐ नमो भगवते वासुदेवाय"
    ]

    public static let builtInMantras: [Mantra] = [
        Mantra(
            id: defaultOmNamahShivayaID,
            name: "Om Namah Shivaya",
            subtitle: "Panchakshara Mantra · Peace & Inner Strength",
            scriptText: builtInScriptsByID[defaultOmNamahShivayaID],
            isDefault: true,
            isCustom: false
        ),
        Mantra(
            id: defaultGayatriID,
            name: "Gayatri Mantra",
            subtitle: "Vedic Chant · Wisdom & Illumination",
            scriptText: builtInScriptsByID[defaultGayatriID],
            isDefault: true,
            isCustom: false
        ),
        Mantra(
            id: defaultMahaMrityunjayaID,
            name: "Maha Mrityunjaya Mantra",
            subtitle: "Healing Mantra · Protection & Calm",
            scriptText: builtInScriptsByID[defaultMahaMrityunjayaID],
            isDefault: true,
            isCustom: false
        ),
        Mantra(
            id: defaultHareKrishnaID,
            name: "Hare Krishna Mantra",
            subtitle: "Maha Mantra · Devotion & Joy",
            scriptText: builtInScriptsByID[defaultHareKrishnaID],
            isDefault: true,
            isCustom: false
        ),
        Mantra(
            id: defaultOmNamahBhagavateID,
            name: "Om Namah Bhagavate",
            subtitle: "Vasudeva Mantra · Harmony & Clarity",
            scriptText: builtInScriptsByID[defaultOmNamahBhagavateID],
            isDefault: true,
            isCustom: false
        ),
        Mantra(
            id: defaultCustomPlaceholderID,
            name: "Custom Mantra",
            subtitle: "Personal Prayer or Affirmation",
            scriptText: nil,
            isDefault: false,
            isCustom: true
        )
    ]
}

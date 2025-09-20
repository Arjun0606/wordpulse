import Foundation

public struct ExampleSentence: Codable, Identifiable, Equatable {
    public let id: UUID
    public let text: String
    public let isCorrect: Bool
    
    public init(id: UUID = UUID(), text: String, isCorrect: Bool) {
        self.id = id
        self.text = text
        self.isCorrect = isCorrect
    }
}

public struct Word: Codable, Identifiable, Equatable {
    public let id: UUID
    public let word: String
    public let definition: String
    public let partOfSpeech: String
    public let difficulty: Int
    public let examples: [ExampleSentence]
    public let createdAt: Date?
    public let generatedBy: String?
    
    public init(
        id: UUID = UUID(),
        word: String,
        definition: String,
        partOfSpeech: String,
        difficulty: Int,
        examples: [ExampleSentence],
        createdAt: Date? = nil,
        generatedBy: String? = nil
    ) {
        self.id = id
        self.word = word
        self.definition = definition
        self.partOfSpeech = partOfSpeech
        self.difficulty = difficulty
        self.examples = examples
        self.createdAt = createdAt
        self.generatedBy = generatedBy
    }
}

public struct WordProgress: Codable, Equatable {
    public var seenCount: Int
    public var correctCount: Int
    public var incorrectCount: Int
    public var lastSeen: Date?
    
    public init(seenCount: Int = 0, correctCount: Int = 0, incorrectCount: Int = 0, lastSeen: Date? = nil) {
        self.seenCount = seenCount
        self.correctCount = correctCount
        self.incorrectCount = incorrectCount
        self.lastSeen = lastSeen
    }
    
    public var accuracy: Double {
        let total = correctCount + incorrectCount
        return total > 0 ? Double(correctCount) / Double(total) : 0.0
    }
}

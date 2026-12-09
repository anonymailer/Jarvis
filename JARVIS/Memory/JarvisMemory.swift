import Foundation

final class JarvisMemory {

private let fileManager = FileManager.default
private var memoryURL: URL {
    let documents = fileManager.urls(
        for: .documentDirectory,
        in: .userDomainMask
    )[0]
    return documents.appendingPathComponent("JarvisMemory.json")
}
struct SavedData: Codable {
    var conversations: [SavedMessage] = []
    var memories: [String] = []
}
struct SavedMessage: Codable {
    let text: String
    let isUser: Bool
}
func load() -> SavedData {
    guard let data = try? Data(contentsOf: memoryURL),
          let saved = try? JSONDecoder().decode(SavedData.self, from: data)
    else {
        return SavedData()
    }
    return saved
}
func save(_ messages: [SavedMessage]) {
    var data = load()
    data.conversations = messages
    saveData(data)
}
func addMemory(_ memory: String) {
    var data = load()
    let cleanMemory = memory.trimmingCharacters(
        in: .whitespacesAndNewlines
    )
    guard !cleanMemory.isEmpty else { return }
    if !data.memories.contains(cleanMemory) {
        data.memories.append(cleanMemory)
    }
    saveData(data)
}
func getMemories() -> [String] {
    load().memories
}
private func saveData(_ data: SavedData) {
    do {
        let encoded = try JSONEncoder().encode(data)
        try encoded.write(
            to: memoryURL,
            options: .atomic
        )
    } catch {
        print("JARVIS MEMORY ERROR: \(error.localizedDescription)")
    }
}

}

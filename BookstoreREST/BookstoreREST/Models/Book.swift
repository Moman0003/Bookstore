import Foundation

struct Book: Identifiable, Codable, Hashable {
    let id: Int
    var title: String
    var price: Double

    init(id: Int = -1, title: String, price: Double) {
        self.id = id
        self.title = title
        self.price = price
    }
}

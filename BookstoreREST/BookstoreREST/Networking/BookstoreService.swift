import Foundation

enum BookstoreError: Error, LocalizedError {
    case badStatus(Int)
    case decodingError
    case unknown

    var errorDescription: String? {
        switch self {
        case .badStatus(let code):
            return "Server returned status \(code)"
        case .decodingError:
            return "Failed to decode response"
        case .unknown:
            return "Unknown error"
        }
    }
}

final class BookstoreService {
    private let baseURL = URL(string: "https://anbo-restbookquerystring.azurewebsites.net/api/")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func getAllBooks() async throws -> [Book] {
        let url = baseURL.appendingPathComponent("books")
        let (data, response) = try await session.data(from: url)

        guard let http = response as? HTTPURLResponse,
              200..<300 ~= http.statusCode else {
            throw BookstoreError.badStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        do {
            return try JSONDecoder().decode([Book].self, from: data)
        } catch {
            throw BookstoreError.decodingError
        }
    }

    func createBook(_ book: Book) async throws -> Book {
        let url = baseURL.appendingPathComponent("books")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(book)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse,
              200..<300 ~= http.statusCode else {
            throw BookstoreError.badStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        return try JSONDecoder().decode(Book.self, from: data)
    }

    func deleteBook(id: Int) async throws {
        let url = baseURL.appendingPathComponent("books/\(id)")
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        let (_, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse,
              200..<300 ~= http.statusCode else {
            throw BookstoreError.badStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }
    }

    func updateBook(id: Int, book: Book) async throws -> Book {
        let url = baseURL.appendingPathComponent("books/\(id)")
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(book)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse,
              200..<300 ~= http.statusCode else {
            throw BookstoreError.badStatus((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        return try JSONDecoder().decode(Book.self, from: data)
    }
}


import Combine
import Foundation

@MainActor
final class BooksViewModel: ObservableObject {
    @Published var books: [Book] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""

    private var allBooks: [Book] = []
    private let service = BookstoreService()

    func loadBooks() async {
        isLoading = true
        errorMessage = ""
        do {
            let result = try await service.getAllBooks()
            allBooks = result
            books = result
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func add(book: Book) async {
        do {
            _ = try await service.createBook(book)
            await loadBooks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func remove(book: Book) async {
        do {
            try await service.deleteBook(id: book.id)
            await loadBooks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func update(id: Int, data: Book) async {
        do {
            _ = try await service.updateBook(id: id, book: data)
            await loadBooks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func sortByTitle(ascending: Bool) {
        books = books.sorted {
            ascending ? $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
                      : $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending
        }
    }

    func sortByPrice(ascending: Bool) {
        books = books.sorted {
            ascending ? $0.price < $1.price : $0.price > $1.price
        }
    }

    func filterByTitle(_ fragment: String) {
        guard !fragment.isEmpty else {
            books = allBooks
            return
        }
        books = allBooks.filter { $0.title.range(of: fragment, options: .caseInsensitive) != nil }
    }
}


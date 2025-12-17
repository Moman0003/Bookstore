import SwiftUI

struct BookDetailView: View {
    @EnvironmentObject var viewModel: BooksViewModel
    @Environment(\.dismiss) private var dismiss

    let book: Book

    @State private var title: String
    @State private var priceStr: String

    init(book: Book) {
        self.book = book
        _title = State(initialValue: book.title)
        _priceStr = State(initialValue: String(book.price))
    }

    var body: some View {
        Form {
            Section("Book details") {
                TextField("Title", text: $title)
                TextField("Price", text: $priceStr)
                    .keyboardType(.decimalPad)
            }

            Section {
                Button("Update") {
                    guard let price = Double(priceStr) else { return }
                    let updated = Book(id: book.id, title: title, price: price)
                    Task {
                        await viewModel.update(id: book.id, data: updated)
                        dismiss()
                    }
                }
            }
        }
        .navigationTitle("Book details")
    }
}

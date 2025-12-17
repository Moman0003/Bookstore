import SwiftUI

struct BookAddView: View {
    @EnvironmentObject var viewModel: BooksViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var priceStr: String = ""
    @State private var titleIsError = false
    @State private var priceIsError = false

    var body: some View {
        Form {
            Section("New book") {
                TextField("Title", text: $title)
                    .overlay(alignment: .trailing) {
                        if titleIsError {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.red)
                        }
                    }

                TextField("Price", text: $priceStr)
                    .keyboardType(.decimalPad)
                    .overlay(alignment: .trailing) {
                        if priceIsError {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.red)
                        }
                    }
            }

            Section {
                Button("Add") {
                    titleIsError = title.isEmpty
                    priceIsError = priceStr.isEmpty || Double(priceStr) == nil
                    guard !titleIsError, !priceIsError,
                          let price = Double(priceStr) else { return }

                    let book = Book(title: title, price: price)
                    Task {
                        await viewModel.add(book: book)
                        dismiss()
                    }
                }
            }
        }
        .navigationTitle("Add a book")
    }
}

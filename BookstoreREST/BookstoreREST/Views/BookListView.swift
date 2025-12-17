import SwiftUI

struct BookListView: View {
    @EnvironmentObject var viewModel: BooksViewModel

    @State private var titleFragment: String = ""
    @State private var sortTitleAscending = true
    @State private var sortPriceAscending = true

    var body: some View {
        VStack {
            if !viewModel.errorMessage.isEmpty {
                Text("Problem: \(viewModel.errorMessage)")
                    .foregroundColor(.red)
                    .padding(.horizontal)
            }

            HStack {
                TextField("Filter by title", text: $titleFragment)
                    .textFieldStyle(.roundedBorder)
                Button("Filter") {
                    viewModel.filterByTitle(titleFragment)
                }
            }
            .padding(.horizontal)

            HStack {
                Button(sortTitleAscending ? "Title ↓" : "Title ↑") {
                    viewModel.sortByTitle(ascending: sortTitleAscending)
                    sortTitleAscending.toggle()
                }
                Button(sortPriceAscending ? "Price ↓" : "Price ↑") {
                    viewModel.sortByPrice(ascending: sortPriceAscending)
                    sortPriceAscending.toggle()
                }
            }
            .padding(.horizontal)

            List {
                ForEach(viewModel.books) { book in
                    NavigationLink(value: book) {
                        HStack {
                            Text(book.title)
                            Spacer()
                            Text(String(format: "%.2f", book.price))
                            Button {
                                Task { await viewModel.remove(book: book) }
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading books...")
                }
            }
        }
        .navigationTitle("Book list")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink {
                    BookAddView()
                } label: {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Reload") {
                    Task { await viewModel.loadBooks() }
                }
            }
        }
        .navigationDestination(for: Book.self) { book in
            BookDetailView(book: book)
        }
        .task {
            await viewModel.loadBooks()
        }
    }
}

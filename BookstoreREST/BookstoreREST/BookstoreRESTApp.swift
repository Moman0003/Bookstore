import SwiftUI

@main
struct BookstoreRESTApp: App {
    @StateObject private var viewModel = BooksViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                BookListView()
            }
            .environmentObject(viewModel)
        }
    }
}

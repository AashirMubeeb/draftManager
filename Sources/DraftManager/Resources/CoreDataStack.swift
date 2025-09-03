import CoreData

@MainActor
public class CoreDataStack {
    public static let shared = CoreDataStack()
    public let container: NSPersistentContainer

    private init() {
        // Load compiled model (.momd), not .xcdatamodeld
        guard let modelURL = Bundle.module.url(forResource: "DraftModel", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: modelURL) else {
            fatalError("Failed to load Core Data model from DraftModel.momd")
        }
        container = NSPersistentContainer(name: "DraftModel", managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Unresolved error \(error)")
            }
        }
    }
    public var context: NSManagedObjectContext {
        container.viewContext
    }
}


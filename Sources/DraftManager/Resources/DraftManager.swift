import CoreData

public protocol DraftConvertible: Codable {
    var id: String { get }
    var size: Data { get }
    var createdDate: Date { get }
    var layerData: [Data] { get }
}

// Type-erased wrapper for returning DraftConvertible from Core Data
public struct AnyDraft: DraftConvertible {
    public let id: String
    public var size: Data
    public let createdDate: Date
    public let layerData: [Data]
    
    public init(id: String,size:Data ,createdDate: Date, layerData: [Data]) {
        self.id = id
        self.size = size
        self.createdDate = createdDate
        self.layerData = layerData
    }
    
    public init<T: DraftConvertible>(_ draft: T) {
        self.id = draft.id
        self.size = draft.size
        self.createdDate = draft.createdDate
        self.layerData = draft.layerData
    }
}

@MainActor
public class DraftManager {
    public static let shared = DraftManager()
    private init() {}
    
    private var context: NSManagedObjectContext {
        CoreDataStack.shared.context
    }
    
    // MARK: - Save Draft
    public func saveDraft<T: DraftConvertible>(_ draft: T, completion: @escaping (Result<Bool, Error>) -> Void) {
        let entity = DraftEntity(context: context)
        entity.id = draft.id
        entity.createdDate = draft.createdDate
        
        // Encode layerData as Data
        do {
            entity.size = try JSONEncoder().encode(draft.size)
            entity.layersData = try JSONEncoder().encode(draft.layerData)
        } catch {
            print("Failed to encode layerData:", error)
            completion(.failure(error))
            return
        }
        
        do {
            try context.save()
            completion(.success(true))
        } catch {
            print("Failed to save draft:", error)
            completion(.failure(error))
        }
    }
    
    // MARK: - Fetch Drafts
    public func fetchDrafts() -> [DraftConvertible] {
        let request: NSFetchRequest<DraftEntity> = DraftEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdDate", ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            
            let drafts: [DraftConvertible] = entities.compactMap { entity in
                guard let id = entity.id,
                      let createdDate = entity.createdDate,
                      let layersData = entity.layersData,
                      let size = entity.size,
                      let decodedLayers = try? JSONDecoder().decode([Data].self, from: layersData),let canvasSize = try? JSONDecoder().decode(Data.self, from: size) else {
                    print("Failed to decode draft entity:", entity)
                    return nil
                }
                
                return AnyDraft(id: id,size: canvasSize ,createdDate: createdDate, layerData: decodedLayers)
            }
            
            return drafts
        } catch {
            print("Failed to fetch drafts:", error)
            return []
        }
    }
    
    // MARK: - Delete Draft
    public func deleteDraft(id: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        let request: NSFetchRequest<DraftEntity> = DraftEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            if let draft = try context.fetch(request).first {
                context.delete(draft)
                try context.save()
                completion(.success(true))
            } else {
                completion(.success(false))
            }
        } catch {
            print("Failed to delete draft:", error)
            completion(.failure(error))
        }
    }
}
public struct CodableCGSize: Codable {
    let width: CGFloat
    let height: CGFloat
    
    init(_ size: CGSize) {
        self.width = size.width
        self.height = size.height
    }
    
    var cgSize: CGSize { CGSize(width: width, height: height) }
}

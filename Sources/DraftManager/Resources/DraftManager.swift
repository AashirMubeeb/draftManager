import CoreData

public protocol DraftConvertible {
    var id: String { get }
    var createdDate: Date { get }
    var layerData: [Data] { get }
    var size:CGSize { get }
    var type:Double { get }
}

// Type-erased wrapper for returning DraftConvertible from Core Data
public struct AnyDraft: DraftConvertible {
    public var type: Double
    public var size: CGSize
    public let id: String
    public let createdDate: Date
    public let layerData: [Data]
    
    public init(id: String,type:Double, createdDate: Date, layerData: [Data],size:CGSize) {
        self.id = id
        self.createdDate = createdDate
        self.layerData = layerData
        self.size = size
        self.type = type
    }
    
    public init<T: DraftConvertible>(_ draft: T) {
        self.id = draft.id
        self.createdDate = draft.createdDate
        self.layerData = draft.layerData
        self.size = draft.size
        self.type = draft.type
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
        entity.size = draft.size.toString
        entity.type = draft.type
        
        // Encode layerData as Data
        do {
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
                      let size = CGSize.fromString(entity.size ?? "0.0,0.0"),
                      let createdDate = entity.createdDate,
                      let layersData = entity.layersData,
                      let decodedLayers = try? JSONDecoder().decode([Data].self, from: layersData) else {
                    print("Failed to decode draft entity:", entity)
                    return nil
                }
              
                return AnyDraft.init(id: id, type: entity.type, createdDate: createdDate, layerData: decodedLayers, size: size)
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
extension CGSize {
    /// Convert CGSize to "width,height"
    var toString: String {
        "\(width),\(height)"
    }
    
    static func fromString(_ string: String) -> CGSize? {
        let parts = string.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 2 else { return nil }
        return CGSize(width: parts[0], height: parts[1])
    }
}

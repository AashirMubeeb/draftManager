//
//  DraftEntity+CoreDataProperties.swift
//  DraftManager
//
//  Created by Aashir on 04/09/2025.
//
//

import Foundation
import CoreData


extension DraftEntity {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DraftEntity> {
        return NSFetchRequest<DraftEntity>(entityName: "DraftEntity")
    }
    @NSManaged public var createdDate: Date?
    @NSManaged public var id: String?
    @NSManaged public var layersData: Data?
    @NSManaged public var size: String?
}

import CoreData

/// 全局 Core Data 栈。
enum PersistenceController {
    static let shared: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ProjectAurora",
                                              managedObjectModel: CoreDataModel.shared)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("❌ 无法加载 Core Data 存储：\(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()

    /// 供预览和单元测试使用的内存容器。
    static func inMemoryContainer() -> NSPersistentContainer {
        let container = NSPersistentContainer(name: "ProjectAurora",
                                              managedObjectModel: CoreDataModel.shared)
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("❌ 无法初始化内存存储：\(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }
}

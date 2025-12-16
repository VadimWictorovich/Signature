//
//  CoreDataService.swift
//  Signature
//
//  Created by Вадим Игнатенко on 2.10.25.
//

import Foundation
import CoreData

final class CoreDataService {
    
    static let shared = CoreDataService()
    
    // MARK: – Контейнер и контекст
    private let container: NSPersistentContainer
    private var context: NSManagedObjectContext { container.viewContext }
    
    private init() {
        container = NSPersistentContainer(name: "Signature")
        container.loadPersistentStores { desc, error in
            if let error = error {
                fatalError("🚨 [CoreData] store failed to load: \(error)")
            }
        }
    }
    
    // MARK: LatestFiles
    func fetchDocuments(with request: NSFetchRequest<ScannedDocument> = ScannedDocument.fetchRequest()) -> [ScannedDocument]  {
        do {
            let documents = try context.fetch(request)
            print("✅ [CoreDataService] получен массив ScannedDocument. Количество: \(documents.count) ")
            return documents
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения ScannedDocument:", error)
            return []
        }
    }
    
    func fetchDocument(id: UUID) -> ScannedDocument? {
        let request: NSFetchRequest<ScannedDocument> = ScannedDocument.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        
        do {
            let document = try context.fetch(request)
            print("✅ [CoreDataService] получена информация по ScannedDocument \(document.first?.title ?? "nil")")
            return document.first
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения ScannedDocument:", error)
            return nil
        }
    }
    
    func createScannedDocument() -> ScannedDocument {
        let document = ScannedDocument(context: context)
        return document
    }
    
    func removeDocument(withId id: UUID) {
        if let object = fetchDocument(id: id) {
            context.delete(object)
            saveData()
            print("✅ [CoreDataService] Удален документ - \(object.title)")
        }
        else {
            print("ℹ️ [CoreDataService] Штамп не найден")
        }
    }
    
    // MARK: STAMP
    
    func fetchStamps(with request: NSFetchRequest<StampData> = StampData.fetchRequest()) -> [StampData] {
        do {
            let stamps = try context.fetch(request)
            print("✅ [CoreDataService] получен массив StampData. Количество: \(stamps.count) ")
            return stamps
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения StampData:", error)
            return []
        }
    }
    
    func fetchStamp(id: UUID) -> StampData? {
        let request: NSFetchRequest<StampData> = StampData.fetchRequest()
        request.predicate = NSPredicate(format: "uuid == %@", id as CVarArg)
        do {
            let stamps = try context.fetch(request)
            print("✅ [CoreDataService] получена информация по StampData \(stamps.first?.name ?? "nil")")
            return stamps.first
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения StampData:", error)
            return nil
        }
    }
    
    func createStamp() -> StampData {
        let stamp = StampData(context: context)
        return stamp
    }
    
    func removeStamp(withId id: UUID) {
        if let object = fetchStamp(id: id) {
            context.delete(object)
            saveData()
            print("✅ [CoreDataService] Удален штамб \(object.name)")
        }
        else {
            print("ℹ️ [CoreDataService] Штамп не найден")
        }
    }
    
    // MARK: Initials
    
    func fetchInitialsSet(with request: NSFetchRequest<InitialsData> = InitialsData.fetchRequest()) -> [InitialsData]  {
        do {
            let initials = try context.fetch(request)
            print("✅ [CoreDataService] получен массив InitialsData. Количество: \(initials.count) ")
            return initials
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения InitialsData:", error)
            return []
        }
    }
    
    func fetchInitial(id: UUID) -> InitialsData? {
        let request: NSFetchRequest<InitialsData> = InitialsData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        do {
            let initial = try context.fetch(request)
            print("✅ [CoreDataService] получена информация по InitialsData \(initial.first?.name ?? "nil")")
            return initial.first
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения InitialsData:", error)
            return nil
        }
    }
    
    func createInitial() -> InitialsData {
        let initial = InitialsData(context: context)
        return initial
    }
    
    func removeInitials(withId id: UUID) {
        if let object = fetchInitial(id: id) {
            context.delete(object)
            saveData()
            print("✅ [CoreDataService] Удалены инициалы \(String(describing: object.name))")
        }
        else {
            print("ℹ️ [CoreDataService] Инициалы не найдены")
        }
    }
    
    
    // MARK: Signature
    
    func fetchSugnatures(with request: NSFetchRequest<SignatureData> = SignatureData.fetchRequest()) -> [SignatureData] {
        do {
            let signatures = try context.fetch(request)
            print("✅ [CoreDataService] получен массив SignatureData. Количество: \(signatures.count) ")
            return signatures
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения SignatureData:", error)
            return []
        }
    }
    
    func fetchSignature(id: UUID) -> SignatureData? {
        let request: NSFetchRequest<SignatureData> = SignatureData.fetchRequest()
        request.predicate = NSPredicate(format: "uuid == %@", id as CVarArg)
        do {
            let signatures = try context.fetch(request)
            print("✅ [CoreDataService] получена информация по SignatureData \(signatures.first?.name ?? "nil")")
            return signatures.first
        }
        catch {
            print("🚨 [CoreDataService] Ошибка получения SignatureData:", error)
            return nil
        }
    }
    
    func createSignature() -> SignatureData {
        let signature = SignatureData(context: context)
        return signature
    }
    
    func removeSignature(withId id: UUID) {
        if let object = fetchSignature(id: id) {
            context.delete(object)
            saveData()
            print("✅ [CoreDataService] Удалена подпись \(object.name)")
        }
        else {
            print("ℹ️ [CoreDataService] Подпись не найдена")
        }
    }
    
    // MARK: SAVE
    
    func saveData() {
        guard context.hasChanges else {
            print("ℹ️ No changes in context, nothing to save")
            return
        }
        do {
            try context.save()
            print("✅ [CoreDataService] Context saved successfully")
        }
        catch {
            print("🚨 [CoreDataService] Failed to save Core Data context:", error)
        }
    }    
}

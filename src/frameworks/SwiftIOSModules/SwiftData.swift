@preconcurrency import Foundation
import Observation

public protocol SchemaProperty {}

public struct PersistentIdentifier: Hashable, Equatable, Sendable {
    private let uuid: UUID
    public init() { self.uuid = UUID() }
}

public protocol BackingData<Model> {
    associatedtype Model: PersistentModel
    var persistentModelID: PersistentIdentifier { get }
    func getValue<Value: Decodable>(forKey keyPath: KeyPath<Model, Value>) -> Value
    func setValue<Value: Encodable>(forKey keyPath: KeyPath<Model, Value>, to newValue: Value)
}

public final class _DefaultBackingData<Model: PersistentModel>: BackingData {
    public let persistentModelID = PersistentIdentifier()
    private var storage: [AnyKeyPath: Any] = [:]
    private let lock = NSLock()

    public init() {}

    public func getValue<Value: Decodable>(forKey keyPath: KeyPath<Model, Value>) -> Value {
        lock.lock()
        let v = storage[keyPath]
        lock.unlock()
        if let typed = v as? Value {
            return typed
        }
        // Check defaultValue in schemaMetadata
        for meta in Model.schemaMetadata where meta.keypath == keyPath {
            if let def = meta.defaultValue as? Value {
                return def
            }
        }
        // Fallback for Optional or standard types via JSON decoding
        if let emptyOpt = _makeEmptyOptional(Value.self) {
            return emptyOpt
        }
        if let decoded = try? JSONDecoder().decode(Value.self, from: Data("{}".utf8)) {
            return decoded
        }
        if let decoded = try? JSONDecoder().decode(Value.self, from: Data("[]".utf8)) {
            return decoded
        }
        if let decoded = try? JSONDecoder().decode(Value.self, from: Data("\"\"".utf8)) {
            return decoded
        }
        if let decoded = try? JSONDecoder().decode(Value.self, from: Data("0".utf8)) {
            return decoded
        }
        if let decoded = try? JSONDecoder().decode(Value.self, from: Data("false".utf8)) {
            return decoded
        }
        fatalError("SwiftData: missing value for \(keyPath) of type \(Value.self)")
    }

    public func setValue<Value: Encodable>(forKey keyPath: KeyPath<Model, Value>, to newValue: Value) {
        lock.lock()
        storage[keyPath] = newValue
        lock.unlock()
    }
}

private protocol _OptionalInit {
    static func _nilValue() -> Self
}
extension Optional: _OptionalInit {
    static func _nilValue() -> Optional<Wrapped> { nil }
}
private func _makeEmptyOptional<T>(_ type: T.Type) -> T? {
    guard let optType = type as? any _OptionalInit.Type else { return nil }
    return optType._nilValue() as? T
}

public protocol PersistentModel: AnyObject, Observable, Identifiable, Hashable {
    associatedtype Root: PersistentModel = Self
    static var schemaMetadata: [Schema.PropertyMetadata] { get }
    var persistentBackingData: any BackingData<Self> { get set }
    init(backingData: any BackingData<Self>)
}

extension PersistentModel {
    public static func createBackingData<T: PersistentModel>() -> some BackingData<T> {
        _DefaultBackingData<T>()
    }

    public var id: PersistentIdentifier {
        persistentBackingData.persistentModelID
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    public func getValue<Value: Decodable>(forKey keyPath: KeyPath<Self, Value>) -> Value {
        persistentBackingData.getValue(forKey: keyPath)
    }

    public func setValue<Value: Encodable>(forKey keyPath: KeyPath<Self, Value>, to newValue: Value) {
        persistentBackingData.setValue(forKey: keyPath, to: newValue)
    }
}

public protocol VersionedSchema {
    static var versionIdentifier: Schema.Version { get }
    static var models: [any PersistentModel.Type] { get }
}

public enum MigrationStage {
    case lightweight(fromVersion: any VersionedSchema.Type, toVersion: any VersionedSchema.Type)
}

public protocol SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { get }
    static var stages: [MigrationStage] { get }
}

open class Schema {
    public struct Version: Hashable, Equatable, CustomStringConvertible, Sendable {
        public let major: Int
        public let minor: Int
        public let patch: Int

        public init(_ major: Int, _ minor: Int, _ patch: Int) {
            self.major = major
            self.minor = minor
            self.patch = patch
        }

        public var description: String {
            "\(major).\(minor).\(patch)"
        }
    }

    public struct PropertyMetadata {
        public let name: String
        public let keypath: AnyKeyPath
        public let defaultValue: Any?
        public let metadata: (any SchemaProperty)?

        public init(name: String, keypath: AnyKeyPath, defaultValue: Any? = nil, metadata: (any SchemaProperty)? = nil) {
            self.name = name
            self.keypath = keypath
            self.defaultValue = defaultValue
            self.metadata = metadata
        }
    }

    open class Attribute: SchemaProperty {
        public struct Option: Hashable, Equatable, Sendable {
            private let raw: Int
            private init(_ raw: Int) { self.raw = raw }
            public static let unique = Option(1)
            public static let externalStorage = Option(2)
            public static let allowsCloudEncryption = Option(3)
            public static let preserveValueOnDeletion = Option(4)
            public static let ephemeral = Option(5)
            public static let spotlight = Option(6)
        }

        public let options: [Option]
        public let originalName: String?
        public let hashModifier: String?

        public init(_ options: Option..., originalName: String? = nil, hashModifier: String? = nil) {
            self.options = options
            self.originalName = originalName
            self.hashModifier = hashModifier
        }
    }

    public let version: Version
    public let models: [any PersistentModel.Type]

    public init(_ types: [any PersistentModel.Type], version: Version = Version(1, 0, 0)) {
        self.models = types
        self.version = version
    }

    public convenience init(versionedSchema: any VersionedSchema.Type) {
        self.init(versionedSchema.models, version: versionedSchema.versionIdentifier)
    }
}

public struct ModelConfiguration {
    public struct GroupContainer: Equatable, Hashable, Sendable {
        private let raw: String
        private init(_ raw: String) { self.raw = raw }
        public static let automatic = GroupContainer("automatic")
        public static let none = GroupContainer("none")
    }

    public struct CloudKitDatabase: Equatable, Hashable, Sendable {
        private let raw: String
        private init(_ raw: String) { self.raw = raw }
        public static let automatic = CloudKitDatabase("automatic")
        public static let none = CloudKitDatabase("none")
    }

    public let name: String?
    public let schema: Schema?
    public let isStoredInMemoryOnly: Bool
    public let allowsSave: Bool
    public let url: URL?

    public init(
        _ name: String? = nil,
        schema: Schema? = nil,
        isStoredInMemoryOnly: Bool = false,
        allowsSave: Bool = true,
        groupContainer: GroupContainer = .automatic,
        cloudKitDatabase: CloudKitDatabase = .automatic
    ) {
        self.name = name
        self.schema = schema
        self.isStoredInMemoryOnly = isStoredInMemoryOnly
        self.allowsSave = allowsSave
        self.url = nil
    }

    public init(
        _ name: String? = nil,
        schema: Schema? = nil,
        url: URL,
        allowsSave: Bool = true,
        cloudKitDatabase: CloudKitDatabase = .automatic
    ) {
        self.name = name
        self.schema = schema
        self.isStoredInMemoryOnly = false
        self.allowsSave = allowsSave
        self.url = url
    }
}

public struct FetchDescriptor<T: PersistentModel> {
    public var predicate: Predicate<T>?
    public var sortBy: [SortDescriptor<T>]

    public init(predicate: Predicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) {
        self.predicate = predicate
        self.sortBy = sortBy
    }
}

open class ModelContainer {
    public let schema: Schema
    public let configurations: [ModelConfiguration]
    fileprivate var objects: [ObjectIdentifier: [AnyObject]] = [:]
    fileprivate let lock = NSLock()
    private lazy var _mainContext: ModelContext = ModelContext(self)

    open var mainContext: ModelContext { _mainContext }

    public init(
        for schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: [ModelConfiguration]
    ) throws {
        _ = migrationPlan
        self.schema = schema
        self.configurations = configurations
    }
}

open class ModelContext {
    public let container: ModelContainer
    open var autosaveEnabled: Bool = true

    public init(_ container: ModelContainer) {
        self.container = container
    }

    open func insert<T: PersistentModel>(_ model: T) {
        let key = ObjectIdentifier(T.self)
        container.lock.lock()
        var list = container.objects[key] ?? []
        if !list.contains(where: { $0 === model }) {
            list.append(model)
        }
        container.objects[key] = list
        container.lock.unlock()
    }

    open func delete<T: PersistentModel>(_ model: T) {
        let key = ObjectIdentifier(T.self)
        container.lock.lock()
        container.objects[key]?.removeAll(where: { $0 === model })
        container.lock.unlock()
    }

    open func save() throws {}

    open func rollback() {}

    open func fetch<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        let key = ObjectIdentifier(T.self)
        container.lock.lock()
        let raw = (container.objects[key] as? [T]) ?? []
        container.lock.unlock()
        var result: [T] = []
        for item in raw {
            if let pred = descriptor.predicate {
                if (try? pred.evaluate(item)) == true {
                    result.append(item)
                }
            } else {
                result.append(item)
            }
        }
        if !descriptor.sortBy.isEmpty {
            result.sort(using: descriptor.sortBy)
        }
        return result
    }

    open func fetchCount<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws -> Int {
        return try fetch(descriptor).count
    }
}

// Additional iOS 14-16 SwiftUI ABI types and modifiers used by real-world iOS apps.
import Foundation
import CoreFoundation
import Combine
import UIKit
import UniformTypeIdentifiers
import CoreTransferable

// MARK: - HoverEffect

public struct HoverEffect {
    private let kind: UInt8
    public static let automatic = HoverEffect(kind: 0)
    public static let highlight = HoverEffect(kind: 1)
    public static let lift = HoverEffect(kind: 2)
}

extension View {
    public func hoverEffect(_ effect: HoverEffect = .automatic) -> some View {
        _darlingIgnoredModifier(self, "hoverEffect")
    }
}

// MARK: - User activity and file importer

extension View {
    public func onContinueUserActivity(_ activityType: String, perform action: @escaping (NSUserActivity) -> Void) -> some View {
        _darlingIgnoredModifier(self, "onContinueUserActivity")
    }

    public func fileImporter(
        isPresented: Binding<Bool>,
        allowedContentTypes: [UTType],
        onCompletion: @escaping (_ result: Result<URL, any Error>) -> Void
    ) -> some View {
        _darlingIgnoredModifier(self, "fileImporter")
    }

    public func fileImporter(
        isPresented: Binding<Bool>,
        allowedContentTypes: [UTType],
        allowsMultipleSelection: Bool,
        onCompletion: @escaping (_ result: Result<[URL], any Error>) -> Void
    ) -> some View {
        _darlingIgnoredModifier(self, "fileImporter")
    }
}

// MARK: - Text.DateStyle and Text.strikethrough / underline

extension Text {
    public struct DateStyle {
        fileprivate enum Kind { case time, date, relative, offset, timer }
        fileprivate let kind: Kind
        public static let time = DateStyle(kind: .time)
        public static let date = DateStyle(kind: .date)
        public static let relative = DateStyle(kind: .relative)
        public static let offset = DateStyle(kind: .offset)
        public static let timer = DateStyle(kind: .timer)
    }

    public init(_ date: Date, style: Text.DateStyle) {
        let formatter = DateFormatter()
        switch style.kind {
        case .time:
            formatter.dateStyle = .none
            formatter.timeStyle = .short
        case .date:
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
        case .relative, .offset, .timer:
            formatter.dateStyle = .short
            formatter.timeStyle = .short
        }
        self.init(verbatim: formatter.string(from: date))
    }

    public func strikethrough(_ isActive: Bool = true, color: Color? = nil) -> Text {
        self
    }

    public func underline(_ isActive: Bool = true, color: Color? = nil) -> Text {
        self
    }
}

// MARK: - Stack Layouts and AnyLayout

public struct _StackLayoutCache {}

@frozen public struct HStackLayout: Layout {
    public var alignment: VerticalAlignment
    public var spacing: CGFloat?

    @inlinable public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment
        self.spacing = spacing
    }

    public typealias AnimatableData = EmptyAnimatableData
    public typealias Cache = _StackLayoutCache

    public func makeCache(subviews: LayoutSubviews) -> _StackLayoutCache { _StackLayoutCache() }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout _StackLayoutCache) -> CGSize {
        let gap = spacing ?? 8
        var totalWidth: CGFloat = 0
        var maxHeight: CGFloat = 0
        for (i, sub) in subviews.enumerated() {
            let s = sub.sizeThatFits(.unspecified)
            totalWidth += s.width + (i > 0 ? gap : 0)
            maxHeight = max(maxHeight, s.height)
        }
        return CGSize(width: totalWidth, height: maxHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout _StackLayoutCache) {
        let gap = spacing ?? 8
        var x = bounds.minX
        for sub in subviews {
            let s = sub.sizeThatFits(.unspecified)
            sub.place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading, proposal: ProposedViewSize(s))
            x += s.width + gap
        }
    }
}

@frozen public struct VStackLayout: Layout {
    public var alignment: HorizontalAlignment
    public var spacing: CGFloat?

    @inlinable public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil) {
        self.alignment = alignment
        self.spacing = spacing
    }

    public typealias AnimatableData = EmptyAnimatableData
    public typealias Cache = _StackLayoutCache

    public func makeCache(subviews: LayoutSubviews) -> _StackLayoutCache { _StackLayoutCache() }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout _StackLayoutCache) -> CGSize {
        let gap = spacing ?? 8
        var maxWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        for (i, sub) in subviews.enumerated() {
            let s = sub.sizeThatFits(.unspecified)
            maxWidth = max(maxWidth, s.width)
            totalHeight += s.height + (i > 0 ? gap : 0)
        }
        return CGSize(width: maxWidth, height: totalHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout _StackLayoutCache) {
        let gap = spacing ?? 8
        var y = bounds.minY
        for sub in subviews {
            let s = sub.sizeThatFits(.unspecified)
            sub.place(at: CGPoint(x: bounds.midX, y: y), anchor: .top, proposal: ProposedViewSize(s))
            y += s.height + gap
        }
    }
}

@usableFromInline internal class AnyLayoutBox {
    func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews) -> CGSize { .zero }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews) {}
}

private final class ConcreteAnyLayoutBox<L: Layout>: AnyLayoutBox {
    let layout: L
    init(_ layout: L) { self.layout = layout }
    override func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews) -> CGSize {
        var cache = layout.makeCache(subviews: subviews)
        return layout.sizeThatFits(proposal: proposal, subviews: subviews, cache: &cache)
    }
    override func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews) {
        var cache = layout.makeCache(subviews: subviews)
        layout.placeSubviews(in: bounds, proposal: proposal, subviews: subviews, cache: &cache)
    }
}

@frozen public struct AnyLayout: Layout {
    @usableFromInline internal var storage: AnyLayoutBox

    public init<L: Layout>(_ layout: L) {
        self.storage = ConcreteAnyLayoutBox(layout)
    }

    public struct Cache {}
    public typealias AnimatableData = _AnyAnimatableData
    public var animatableData: _AnyAnimatableData {
        get { .zero }
        set {}
    }

    public func makeCache(subviews: AnyLayout.Subviews) -> AnyLayout.Cache { Cache() }
    public func updateCache(_ cache: inout AnyLayout.Cache, subviews: AnyLayout.Subviews) {}
    public func spacing(subviews: AnyLayout.Subviews, cache: inout AnyLayout.Cache) -> ViewSpacing { ViewSpacing() }
    public func sizeThatFits(proposal: ProposedViewSize, subviews: AnyLayout.Subviews, cache: inout AnyLayout.Cache) -> CGSize {
        storage.sizeThatFits(proposal: proposal, subviews: subviews)
    }
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: AnyLayout.Subviews, cache: inout AnyLayout.Cache) {
        storage.placeSubviews(in: bounds, proposal: proposal, subviews: subviews)
    }
    public func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: AnyLayout.Subviews, cache: inout AnyLayout.Cache) -> CGFloat? { nil }
    public func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: AnyLayout.Subviews, cache: inout AnyLayout.Cache) -> CGFloat? { nil }
}

// MARK: - ShareLink

public struct SharePreview<Image: Transferable, Icon: Transferable> {
    public init(_ title: Text) {}
    public init(_ titleKey: LocalizedStringKey) {}
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S) {}
    public init(_ title: Text, image: Image) {}
    public init(_ title: Text, icon: Icon) {}
    public init(_ title: Text, image: Image, icon: Icon) {}
}

public struct DefaultShareLinkLabel: View {
    private let title: Text
    fileprivate init(_ title: Text = Text(verbatim: "Share")) {
        self.title = title
    }
    public var body: some View {
        title
    }
}

public struct ShareLink<Data, PreviewImage, PreviewIcon, Label>: View
where Data: RandomAccessCollection,
      PreviewImage: Transferable,
      PreviewIcon: Transferable,
      Label: View,
      Data.Element: Transferable {
    private let labelView: Label

    fileprivate init(_label: Label) {
        self.labelView = _label
    }

    public init(items: Data, subject: Text? = nil, message: Text? = nil, preview: @escaping (Data.Element) -> SharePreview<PreviewImage, PreviewIcon>, @ViewBuilder label: () -> Label) {
        self.labelView = label()
    }

    public var body: some View {
        Button(action: {}, label: { labelView })
    }
}

extension ShareLink {
    public init<I>(item: I, subject: Text? = nil, message: Text? = nil, preview: SharePreview<PreviewImage, PreviewIcon>, @ViewBuilder label: () -> Label)
    where Data == CollectionOfOne<I>, I: Transferable {
        self.init(_label: label())
    }
}

extension ShareLink where PreviewImage == Never, PreviewIcon == Never, Data.Element == URL {
    public init(items: Data, subject: Text? = nil, message: Text? = nil, @ViewBuilder label: () -> Label) {
        self.init(_label: label())
    }
}

extension ShareLink where PreviewImage == Never, PreviewIcon == Never, Data.Element == String {
    public init(items: Data, subject: Text? = nil, message: Text? = nil, @ViewBuilder label: () -> Label) {
        self.init(_label: label())
    }
}

extension ShareLink where PreviewImage == Never, PreviewIcon == Never {
    public init(item: URL, subject: Text? = nil, message: Text? = nil, @ViewBuilder label: () -> Label) where Data == CollectionOfOne<URL> {
        self.init(_label: label())
    }
    public init(item: String, subject: Text? = nil, message: Text? = nil, @ViewBuilder label: () -> Label) where Data == CollectionOfOne<String> {
        self.init(_label: label())
    }
}

extension ShareLink where PreviewImage == Never, PreviewIcon == Never, Label == DefaultShareLinkLabel {
    public init(item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> {
        self.init(_label: DefaultShareLinkLabel())
    }
    public init(item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.init(_label: DefaultShareLinkLabel())
    }
    public init(_ titleKey: LocalizedStringKey, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> {
        self.init(_label: DefaultShareLinkLabel(Text(titleKey)))
    }
    public init(_ titleKey: LocalizedStringKey, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.init(_label: DefaultShareLinkLabel(Text(titleKey)))
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> {
        self.init(_label: DefaultShareLinkLabel(Text(verbatim: String(title))))
    }
    @_disfavoredOverload public init<S: StringProtocol>(_ title: S, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.init(_label: DefaultShareLinkLabel(Text(verbatim: String(title))))
    }
    public init(_ title: Text, item: URL, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<URL> {
        self.init(_label: DefaultShareLinkLabel(title))
    }
    public init(_ title: Text, item: String, subject: Text? = nil, message: Text? = nil) where Data == CollectionOfOne<String> {
        self.init(_label: DefaultShareLinkLabel(title))
    }
}

// MARK: - NavigationViewStyle & StackNavigationViewStyle

public struct _NavigationViewStyleConfiguration {
    public struct Content: View {
        public typealias Body = Never
    }
}

public protocol NavigationViewStyle {
    associatedtype _Body: View
    @ViewBuilder func _body(configuration: _NavigationViewStyleConfiguration) -> Self._Body
    associatedtype _Body2: View = EmptyView
    @ViewBuilder func _columnBasedBody(configuration: _NavigationViewStyleConfiguration) -> Self._Body2
}

extension NavigationViewStyle where _Body2 == EmptyView {
    public func _columnBasedBody(configuration: _NavigationViewStyleConfiguration) -> EmptyView {
        EmptyView()
    }
}

public struct StackNavigationViewStyle: NavigationViewStyle {
    public init() {}
    public func _body(configuration: _NavigationViewStyleConfiguration) -> some View {
        EmptyView()
    }
    public func _columnBasedBody(configuration: _NavigationViewStyleConfiguration) -> some View {
        EmptyView()
    }
}

extension View {
    public func navigationViewStyle<S: NavigationViewStyle>(_ style: S) -> some View {
        _darlingIgnoredModifier(self, "navigationViewStyle")
    }
}

// MARK: - ModifiedContent: Scene

extension ModifiedContent: Scene where Content: Scene, Modifier: _SceneModifier {
    public static func _makeScene(scene: _GraphValue<ModifiedContent<Content, Modifier>>, inputs: _SceneInputs) -> _SceneOutputs {
        Modifier._makeScene(modifier: _GraphValue(value: scene.value.modifier), inputs: inputs) { _, inputs in
            Content._makeScene(scene: _GraphValue(value: scene.value.content), inputs: inputs)
        }
    }
    public var body: Never { fatalError("ModifiedContent has no body") }
}

// MARK: - Additional View modifiers & effects

extension View {
    public func environmentObject<T: ObservableObject>(_ object: T) -> some View {
        environment(T.environmentStore, object)
    }

    public func hidden() -> some View {
        _darlingIgnoredModifier(self, "hidden")
    }

    public func onLongPressGesture(
        minimumDuration: Double = 0.5,
        maximumDistance: CGFloat = 10,
        pressing: ((Bool) -> Void)? = nil,
        perform action: @escaping () -> Void
    ) -> some View {
        _darlingIgnoredModifier(self, "onLongPressGesture")
    }
}

@frozen public struct _ContrastEffect: ViewModifier, Animatable, Equatable {
    public var amount: Double
    public var animatableData: Double {
        get { amount }
        set { amount = newValue }
    }
    public init(amount: Double) { self.amount = amount }
    public static func _makeView(modifier: _GraphValue<_ContrastEffect>, inputs: _ViewInputs, body: @escaping (_Graph, _ViewInputs) -> _ViewOutputs) -> _ViewOutputs {
        body(_Graph(), inputs)
    }
    public typealias Body = Never
}

@frozen public struct _GrayscaleEffect: ViewModifier, Animatable, Equatable {
    public var amount: Double
    public var animatableData: Double {
        get { amount }
        set { amount = newValue }
    }
    public init(amount: Double) { self.amount = amount }
    public static func _makeView(modifier: _GraphValue<_GrayscaleEffect>, inputs: _ViewInputs, body: @escaping (_Graph, _ViewInputs) -> _ViewOutputs) -> _ViewOutputs {
        body(_Graph(), inputs)
    }
    public typealias Body = Never
}

extension EdgeInsets {
    public init(_ nsEdgeInsets: UIKit.NSDirectionalEdgeInsets) {
        self.init(top: nsEdgeInsets.top, leading: nsEdgeInsets.leading, bottom: nsEdgeInsets.bottom, trailing: nsEdgeInsets.trailing)
    }
}

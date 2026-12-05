import SwiftUI
import Testing
@testable import SwiftUIExtensions

private struct Item: Identifiable, Equatable, Sendable {
    let id: Int
    var tag = ""
}

private let items = [Item(id: 1), Item(id: 2), Item(id: 3)]

// Argument tables live at file scope: `@Test(arguments:)` cannot reference
// actor-isolated statics, and these rows must be plain Sendable values.
private let booleanGetCases: [(value: String?, expected: Bool)] = [
    (nil, false),
    ("hello", true),
]

private let equalsGetCases: [(storedValue: Int?, expected: Bool)] = [
    (nil, false),
    (7, false),
    (42, true),
]

@MainActor @Suite("Binding helpers", .tags(.bindings))
struct BindingTests {
    @Test("Nil-coalescing binding falls back to default and writes through")
    func bindingNilCoalescingOperator() {
        var value: Int? = nil
        let optionalBinding = Binding<Int?>(
            get: { value },
            set: { value = $0 }
        )
        let nonOptionalBinding = optionalBinding ?? 42

        // Should return the default value when nil
        #expect(nonOptionalBinding.wrappedValue == 42)

        // Setting the non-optional binding updates the original value
        nonOptionalBinding.wrappedValue = 100
        #expect(value == 100)
        #expect(nonOptionalBinding.wrappedValue == 100)

        // Setting the original value to nil again
        value = nil
        #expect(nonOptionalBinding.wrappedValue == 42)
    }

    // MARK: - Key-path binding

    private func idBinding(_ selected: ValueBox<Item?>, in items: [Item]) -> Binding<Int?> {
        Binding<Int?>(selected.binding, key: \.id, in: items)
    }

    @Test("The ID of the selection is read back", arguments: [Item?.none, items[1]])
    private func keyPathBindingGet(selection: Item?) {
        let selected = ValueBox<Item?>(selection)

        #expect(idBinding(selected, in: items).wrappedValue == selection?.id)
    }

    @Test("Setting an ID updates the selection; an unknown one leaves it", arguments: [
        (id: Int?(3), selected: Int?(3)),
        (id: Int?(99), selected: Int?(1)),
        (id: Int?.none, selected: Int?.none),
    ])
    func keyPathBindingSet(id: Int?, selected expected: Int?) {
        let selected = ValueBox<Item?>(items[0])

        idBinding(selected, in: items).wrappedValue = id

        #expect(selected.value?.id == expected)
    }

    @Test("A repeated ID matches the first element")
    func keyPathBindingRepeatedID() {
        let repeated = [Item(id: 1, tag: "first"), Item(id: 1, tag: "second"), Item(id: 2, tag: "other")]
        let selected = ValueBox<Item?>(repeated[2])

        idBinding(selected, in: repeated).wrappedValue = 1

        #expect(selected.value?.tag == "first")
    }

    // MARK: - boolean() — get cases (parameterized)

    @Test("Boolean get reflects nil-ness of wrapped value", arguments: booleanGetCases)
    func booleanGet(value: String?, expected: Bool) {
        let box = ValueBox<String?>(value)
        #expect(box.binding.boolean().wrappedValue == expected)
    }

    // MARK: - boolean() — mutation tests

    @Test("Setting boolean to false writes nil")
    func booleanSetFalseWritesNil() {
        let box = ValueBox<String?>("hello")
        box.binding.boolean().wrappedValue = false
        #expect(box.value == nil)
    }

    @Test("Setting boolean to true leaves existing value unchanged")
    func booleanSetTrueIsNoOp() {
        let box = ValueBox<String?>("hello")
        box.binding.boolean().wrappedValue = true
        #expect(box.value == "hello")
    }

    // MARK: - equals(_:) — get cases (parameterized)

    @Test("Equals get reflects value equality", arguments: equalsGetCases)
    func equalsGet(storedValue: Int?, expected: Bool) {
        let box = ValueBox<Int?>(storedValue)
        #expect(box.binding.equals(42).wrappedValue == expected)
    }

    // MARK: - equals(_:) — mutation tests

    @Test("Setting equals to true writes the target value")
    func equalsSetTrueWritesValue() {
        let box = ValueBox<Int?>(nil)
        box.binding.equals(42).wrappedValue = true
        #expect(box.value == 42)
    }

    @Test("Setting equals to false when currently equal writes nil")
    func equalsSetFalseWhenEqualWritesNil() {
        let box = ValueBox<Int?>(42)
        box.binding.equals(42).wrappedValue = false
        #expect(box.value == nil)
    }

    @Test("Setting equals to false when not equal is a no-op")
    func equalsSetFalseWhenNotEqualIsNoOp() {
        let box = ValueBox<Int?>(7)
        box.binding.equals(42).wrappedValue = false
        #expect(box.value == 7)
    }
}

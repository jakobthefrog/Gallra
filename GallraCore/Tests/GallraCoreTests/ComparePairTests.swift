import Testing
@testable import GallraCore

@Suite struct ComparePairTests {
    @Test func replacesTheChosenSlot() {
        #expect(ComparePair.placing("c", in: 0, of: ["a", "b"]) == ["c", "b"])
        #expect(ComparePair.placing("c", in: 1, of: ["a", "b"]) == ["a", "c"])
    }

    @Test func swapsWhenAlreadyOnTheOtherSide() {
        #expect(ComparePair.placing("b", in: 0, of: ["a", "b"]) == ["b", "a"])
        #expect(ComparePair.placing("a", in: 1, of: ["a", "b"]) == ["b", "a"])
    }

    @Test func samePhotoInSameSlotChangesNothing() {
        #expect(ComparePair.placing("a", in: 0, of: ["a", "b"]) == ["a", "b"])
    }
}

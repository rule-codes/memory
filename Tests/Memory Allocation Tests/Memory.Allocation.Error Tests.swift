import Memory
import Memory_Allocation
import Testing

@Suite struct `Memory.Allocation.Error Tests` {
    @Test func `exhaustion says that memory is out`() {
        #expect(Memory.Allocation.Error.exhausted.description == "out of memory")
    }
}

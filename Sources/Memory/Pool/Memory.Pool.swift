public import Cardinal
import Index
public import Tagged

extension Memory {
    @frozen public enum Pool {
    }
}

extension Memory.Pool {

    public typealias Count = Tagged::Tagged<Slot, Cardinal::Cardinal>

}

package api.metric

public enum SdkDataformat {
    OT | SW

    public func value(): Int16 {
        match (this) {
            case OT => return 1
            case SW => return 2
        }
    }
}

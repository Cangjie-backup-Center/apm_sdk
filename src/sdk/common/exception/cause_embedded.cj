package apm_sdk.sdk.common.exception

public interface CauseEmbedded {
    func getCause(): ?Exception
}
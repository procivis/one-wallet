import SwiftUI
import IdentityDocumentServices
import IdentityDocumentServicesUI
import CoreModules
import ProcivisOneCore
import ProcivisOneCoreSwiftUI

@Observable
final class ResponseHandler: DcApiResponseHandler {
    
    var continuation: CheckedContinuation<Data, Never>?
    
    private let context: ISO18013MobileDocumentRequestContext
    
    init(context: ISO18013MobileDocumentRequestContext) {
        self.context = context
    }
    
    func onSubmit(response: String) throws {
        guard let continuation,
              let responseData = Data(base64URLEncoded: response) else {
            context.cancel()
            return
        }
        continuation.resume(returning: responseData)
    }
    
    func onReject() throws {
        context.cancel()
    }
}

struct DocumentProviderView: View {
    
    enum ProviderError: Error {
        case configSerializationFailed
        case rawRequestParsingError
        case missingOrigin
        case invalidInvitation
        case presentationDefinitionError
        case unknown
    }
    
    struct Document: Identifiable {
        
        let id: String
        let name: String
    }
    
    private let organisationId = "11111111-2222-3333-a444-ffffffffffff"
    
    private let config = [
        "issuanceProtocol": [
            "OPENID4VCI_FINAL1": [
                "params": [
                    "private": [
                        "encryption": CORE_ENCRYPTION
                    ]
                ]
            ],
            "OPENID4VCI_FINAL1_HAIP": [
                "params": [
                    "private": [
                        "encryption": CORE_ENCRYPTION
                    ]
                ]
            ],
            "OPENID4VCI_FINAL1_SWIYU": [
                "params": [
                    "private": [
                        "encryption": CORE_ENCRYPTION
                    ]
                ]
            ]
        ],
        "keyStorage": [
            "INTERNAL": [
                "params": [
                    "private": [
                        "encryption": CORE_ENCRYPTION
                    ]
                ]
            ],
            "SECURE_ELEMENT": [
                "display": "keyStorage.secureElement",
                "params": [ "private": [ "aliasPrefix": "ch.procivis.one.wallet.keys" ] ],
                "type": "SECURE_ELEMENT"
            ]
        ],
        "transport": [
            "BLE": [
                "enabled": false
            ],
            "HTTP": [
                "enabled": true
            ],
            "MQTT": [
                "enabled": false
            ]
        ],
        "verificationProtocol": [
            "ISO_MDL": [
                "enabled": true
            ]
        ]
    ]
    
    private let walletProviderUri = WALLET_PROVIDER_URL
    
    let context: ISO18013MobileDocumentRequestContext
    private let store = IdentityDocumentProviderRegistrationStore()
    private var responseHandler: ResponseHandler!
    
    @State private var path = NavigationPath()
    @State private var oneCore: ProcivisOneCoreSwiftUI.OneCore?
    @State private var proofRequest: ProofRequest?
    @State private var credentials: [CredentialListItem] = []
    
    init(context: ISO18013MobileDocumentRequestContext) {
        self.context = context
        self.responseHandler = ResponseHandler(context: context)
    }
    
    var body: some View {
        Group {
            if let proofRequest, let oneCore {
                NavigationStack(path: $path) {
                    ProofRequestNavigationStack(proofRequest: proofRequest, hideNavigationBars: true, onDismiss: self.context.cancel, path: $path)
                        .environmentObject(oneCore)
                }
            } else {
                LoadingResultView()
            }
        }
        .task {
            do {
                guard let jsonData = try? JSONSerialization.data(withJSONObject: config),
                      let configJson = String(data: jsonData, encoding: .utf8) else {
                    throw ProviderError.configSerializationFailed
                }
                let appId = APP_ID as String
                let appGroupContainer = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.\(appId)")
                let dataDirPath = appGroupContainer?.appendingPathComponent("Library", isDirectory: true).appendingPathComponent("Application Support", isDirectory: true).path
                self.oneCore = try ProcivisOneCoreSwiftUI.OneCore(
                    organisationId: organisationId,
                    configJson: configJson,
                    walletProviderUri: walletProviderUri,
                    dataDirPath: dataDirPath,
                )
                try await context.sendResponse { rawRequest in
                    try await self.handleProofRequest(rawRequest: rawRequest)
                    let responseData: Data = await withCheckedContinuation { continuation in
                        Task { @MainActor in
                            self.responseHandler.continuation = continuation
                        }
                    }
                    return ISO18013MobileDocumentResponse(responseData: responseData)
                }
            } catch {
                NSLog("Error: \(error)")
            }
        }
    }
    
    @MainActor
    private func handleProofRequest(rawRequest: IdentityDocumentWebPresentmentRawRequest) async throws {
        guard let request = try JSONSerialization.jsonObject(with: rawRequest.requestData, options: []) as? [String: String],
              let deviceRequest = request["deviceRequest"],
              let encryptionInfo = request["encryptionInfo"] else {
            throw ProviderError.rawRequestParsingError
        }
        guard let origin = context.requestingWebsiteOrigin?.absoluteString else {
            throw ProviderError.missingOrigin
        }
        let invitationResult = try await oneCore?.handleInvitation(
            data: .iso18013DcApi(
                deviceRequest: deviceRequest,
                encryptionInfo: encryptionInfo,
                origin: origin,
                responseHandler: self.responseHandler,
            )
        )
        guard let proofRequest = invitationResult?.proofRequestProps else {
            throw ProviderError.invalidInvitation
        }
        self.proofRequest = proofRequest
    }
}

extension Data {
    
    init?(base64URLEncoded base64URLString: String) {
        // 1. Replace URL-safe characters with standard Base64 characters
        var base64 = base64URLString
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        
        // 2. Add back missing padding '=' characters
        let remainder = base64.count % 4
        if remainder > 0 {
            base64.append(String(repeating: "=", count: 4 - remainder))
        }
        
        // 3. Initialize using standard Base64 decoding
        self.init(base64Encoded: base64)
    }
}

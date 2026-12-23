import Foundation
#if !SKIP && canImport(UIKit)
import AuthenticationServices
import CryptoKit
import UIKit
#endif

/// Lo que devuelve Google al entrar: con esto Firebase arma la credencial.
struct TokensGoogle {
    var idToken: String
    var accessToken: String
}

enum ErrorGoogle: Error {
    /// Falta activar Google en Firebase (y bajar la configuración nueva).
    case sinConfigurar
}

/// "Entrar con Google". Android usa Credential Manager; iPhone abre la página de Google (OAuth con PKCE).
@MainActor enum EntradaGoogle {
    /// nil si la persona cerró la ventana.
    static func pedir() async throws -> TokensGoogle? {
        #if SKIP
        let token = try await tokenGoogleAndroid()
        if token == "sin-configurar" { throw ErrorGoogle.sinConfigurar }
        if token.isEmpty { return nil }
        return TokensGoogle(idToken: token, accessToken: "")
        #elseif canImport(UIKit)
        return try await VentanaGoogle().pedir()
        #else
        // En la Mac (donde corren las pruebas) no hay ventana de Google.
        throw ErrorGoogle.sinConfigurar
        #endif
    }
}

#if !SKIP && canImport(UIKit)
/// iPhone: abre la página de Google en una ventana segura del sistema y canjea el código por los tokens.
@MainActor final class VentanaGoogle: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var sesion: ASWebAuthenticationSession? = nil

    func pedir() async throws -> TokensGoogle? {
        // Los datos salen de GoogleService-Info.plist cuando Google está activado en Firebase.
        guard let ruta = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let datos = NSDictionary(contentsOfFile: ruta),
              let cliente = datos["CLIENT_ID"] as? String,
              let esquema = datos["REVERSED_CLIENT_ID"] as? String else { throw ErrorGoogle.sinConfigurar }
        let vuelta = esquema + ":/oauth2redirect"
        // PKCE: un secreto de un solo uso, para que nadie más pueda canjear el código.
        let verificador = Self.azar(64)
        let desafio = Self.base64url(Data(SHA256.hash(data: Data(verificador.utf8))))
        var url = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        url.queryItems = [
            URLQueryItem(name: "client_id", value: cliente),
            URLQueryItem(name: "redirect_uri", value: vuelta),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid email profile"),
            URLQueryItem(name: "code_challenge", value: desafio),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "prompt", value: "select_account")
        ]
        guard let direccion = url.url else { throw ErrorGoogle.sinConfigurar }
        let respuesta: URL? = try await withCheckedThrowingContinuation { espera in
            let s = ASWebAuthenticationSession(url: direccion, callbackURLScheme: esquema) { url, error in
                if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
                    espera.resume(returning: nil)
                } else if let error {
                    espera.resume(throwing: error)
                } else {
                    espera.resume(returning: url)
                }
            }
            s.presentationContextProvider = self
            sesion = s
            s.start()
        }
        guard let respuesta,
              let codigo = URLComponents(url: respuesta, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value
        else { return nil }
        // Canjea el código por los tokens.
        var pedido = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        pedido.httpMethod = "POST"
        pedido.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        var cuerpo = URLComponents()
        cuerpo.queryItems = [
            URLQueryItem(name: "code", value: codigo),
            URLQueryItem(name: "client_id", value: cliente),
            URLQueryItem(name: "redirect_uri", value: vuelta),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
            URLQueryItem(name: "code_verifier", value: verificador)
        ]
        pedido.httpBody = cuerpo.percentEncodedQuery?.data(using: .utf8)
        let (datosToken, _) = try await URLSession.shared.data(for: pedido)
        guard let json = try JSONSerialization.jsonObject(with: datosToken) as? [String: Any],
              let idToken = json["id_token"] as? String else { throw URLError(.badServerResponse) }
        return TokensGoogle(idToken: idToken, accessToken: json["access_token"] as? String ?? "")
    }

    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first ?? ASPresentationAnchor()
        }
    }

    private static func azar(_ largo: Int) -> String {
        let letras = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        return String((0..<largo).map { _ in letras[Int.random(in: 0..<letras.count)] })
    }

    private static func base64url(_ datos: Data) -> String {
        datos.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    }
}
#endif

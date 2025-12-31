import Foundation
import GoogleSignIn
import Combine
import UIKit

protocol AuthManagerProtocol {
    var isLoggedIn: AnyPublisher<Bool, Never> { get }
    var currentUser: AnyPublisher<UserModel?, Never> { get }
    func signInWithGoogle() -> AnyPublisher<UserModel, AuthError>
    func signOut() -> AnyPublisher<Void, AuthError>
}

class AuthManager: AuthManagerProtocol {
    static let shared = AuthManager()
    
    private let userDefaults = UserDefaults.standard
    private let isLoggedInSubject = CurrentValueSubject<Bool, Never>(false)
    private let currentUserSubject = CurrentValueSubject<UserModel?, Never>(nil)
    
    var isLoggedIn: AnyPublisher<Bool, Never> { isLoggedInSubject.eraseToAnyPublisher() }
    var currentUser: AnyPublisher<UserModel?, Never> { currentUserSubject.eraseToAnyPublisher() }
    
    private init() { loadUserFromStorage() }
    
    private func loadUserFromStorage() {
        guard userDefaults.bool(forKey: Constants.UserDefaults.isLoggedInKey),
              let userId = userDefaults.string(forKey: Constants.UserDefaults.userIdKey),
              let userName = userDefaults.string(forKey: Constants.UserDefaults.userNameKey),
              let userEmail = userDefaults.string(forKey: Constants.UserDefaults.userEmailKey) else { return }
        
        let profileImageURL = userDefaults.string(forKey: Constants.UserDefaults.userProfileImageKey)
        let user = UserModel(id: userId, name: userName, email: userEmail, profileImageURL: profileImageURL)
        
        currentUserSubject.send(user)
        isLoggedInSubject.send(true)
    }
    
    func signInWithGoogle() -> AnyPublisher<UserModel, AuthError> {
        return Future { [weak self] promise in
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let presentingViewController = windowScene.windows.first?.rootViewController else {
                promise(.failure(.signInFailed))
                return
            }
            
            GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { [weak self] result, error in
                guard error == nil,
                      let user = result?.user,
                      let profile = user.profile else {
                    promise(.failure(.signInFailed))
                    return
                }
                
                let userModel = UserModel(
                    id: user.userID ?? "unknown",
                    name: profile.name,
                    email: profile.email,
                    profileImageURL: profile.imageURL(withDimension: 150)?.absoluteString
                )
                
                self?.saveUserToStorage(userModel)
                self?.currentUserSubject.send(userModel)
                self?.isLoggedInSubject.send(true)
                promise(.success(userModel))
            }
        }.eraseToAnyPublisher()
    }
    
    func signOut() -> AnyPublisher<Void, AuthError> {
        return Future { [weak self] promise in
            GIDSignIn.sharedInstance.signOut()
            self?.clearUserFromStorage()
            self?.currentUserSubject.send(nil)
            self?.isLoggedInSubject.send(false)
            promise(.success(()))
        }.eraseToAnyPublisher()
    }
    
    private func saveUserToStorage(_ user: UserModel) {
        userDefaults.set(user.id, forKey: Constants.UserDefaults.userIdKey)
        userDefaults.set(user.name, forKey: Constants.UserDefaults.userNameKey)
        userDefaults.set(user.email, forKey: Constants.UserDefaults.userEmailKey)
        userDefaults.set(user.profileImageURL, forKey: Constants.UserDefaults.userProfileImageKey)
        userDefaults.set(true, forKey: Constants.UserDefaults.isLoggedInKey)
    }
    
    private func clearUserFromStorage() {
        [Constants.UserDefaults.userIdKey, Constants.UserDefaults.userNameKey, 
         Constants.UserDefaults.userEmailKey, Constants.UserDefaults.userProfileImageKey]
            .forEach { userDefaults.removeObject(forKey: $0) }
        userDefaults.set(false, forKey: Constants.UserDefaults.isLoggedInKey)
    }
}

enum AuthError: Error {
    case signInFailed, signOutFailed, userNotFound
}


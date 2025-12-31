import Foundation

struct Constants {
    struct API {
        static var unsplashAccessKey: String {
            return Bundle.main.object(forInfoDictionaryKey: "UnsplashAPIKey") as? String ?? ""
        }
        static let baseURL = "https://api.unsplash.com"
        static let defaultQuery = "nature"
        static let perPage = 20
    }
    
    struct UserDefaults {
        static let userIdKey = "user_id"
        static let userNameKey = "user_name"
        static let userEmailKey = "user_email"
        static let userProfileImageKey = "user_profile_image"
        static let isLoggedInKey = "is_logged_in"
    }
    
    struct Storyboards {
        static let auth = "Auth"
        static let gallery = "Gallery"
        static let profile = "Profile"
    }
    
    struct ViewControllers {
        static let login = "LoginViewController"
        static let gallery = "GalleryViewController"
        static let profile = "ProfileViewController"
        static let imagePreview = "ImagePreviewViewController"
    }
}

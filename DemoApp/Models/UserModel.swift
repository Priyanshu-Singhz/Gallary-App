//
//  UserModel.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import Foundation

struct UserModel {
    let id: String
    let name: String
    let email: String
    let profileImageURL: String?
    
    init(id: String, name: String, email: String, profileImageURL: String? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.profileImageURL = profileImageURL
    }
}

//
//  Post.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import Foundation

struct PostsResponse: Decodable {
    let posts: [PostPreview]
}

struct PostPreview: Decodable, Hashable, Sendable {
    let postId: Int
    let timeshamp: Int
    let title: String
    let previewText: String
    let likesCount: Int

    enum CodingKeys: String, CodingKey {
        case postId, timeshamp, title
        case previewText = "preview_text"
        case likesCount = "likes_count"
    }
}

struct PostDetailResponse: Decodable {
    let post: PostDetail
}

struct PostDetail: Decodable {
    let postId: Int
    let timeshamp: Int
    let title: String
    let text: String
    let postImage: String
    let likesCount: Int

    enum CodingKeys: String, CodingKey {
        case postId, timeshamp, title, text, postImage
        case likesCount = "likes_count"
    }
}

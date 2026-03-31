//
//  Item.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}

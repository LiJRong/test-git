//
//  Item.swift
//  好梦·Good_night
//
//  Created by 李锦荣 on 2025/11/9.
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

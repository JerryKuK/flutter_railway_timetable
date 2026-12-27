//
//  RailwayWidgetBundle.swift
//  RailwayWidget
//
//  Created by 彭鈞亮 on 2026/5/1.
//

import WidgetKit
import SwiftUI

@main
struct RailwayWidgetBundle: WidgetBundle {
    var body: some Widget {
        RailwayWidget()
        HSRMediumWidget()
        TransferMediumWidget()
    }
}

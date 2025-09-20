//
//  F1StatsWidgetBundle.swift
//  F1StatsWidget
//
//  Created by Akshat Dutt Kaushik on 11/09/25.
//

import WidgetKit
import SwiftUI

@main
struct F1StatsWidgetBundle: WidgetBundle {
    var body: some Widget {
        F1StatsWidget()
        F1StatsWidgetControl()
        F1StatsWidgetLiveActivity()
    }
}

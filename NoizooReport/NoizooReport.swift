//
//  NoizooReport.swift
//  NoizooReport
//
//  Created by 落合遼梧 on 2026/06/18.
//

import DeviceActivity
import ExtensionKit
import SwiftUI

@main
struct NoizooReport: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        // Create a report for each DeviceActivityReport.Context that your app supports.
        TotalActivityReport { configuration in
            TotalActivityView(configuration: configuration)
        }
        // Add more reports here...
    }
}

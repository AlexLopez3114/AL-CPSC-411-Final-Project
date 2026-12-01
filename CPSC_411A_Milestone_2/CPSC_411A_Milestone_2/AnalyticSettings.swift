//
//  AnalyticSettings.swift
//  CPSC_411A_Milestone_2
//
//  Created by csuftitan on 11/30/26.
//

import SwiftUI
import CoreData

struct AnalyticSettings: View {
    // 11 StudentFormView Reference
    private let viewContext = PersistenceController.shared.container.viewContext
    
    
    // Passed Analytics
    @ObservedObject var analyticSettings : Analytics
    
    
    var body: some View {
        VStack (spacing: 40) {
            // Title
            Text("Analytic Settings")
                .fontDesign(.rounded)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.pink)
                .underline(true, color: .pink)
            
            
            // VStack of Analytic Buttons
            VStack (alignment: .leading, spacing: 10) {
                // HStack for Net Total Analytic
                HStack (spacing: 10) {
                    Text("Net Total:")
                        .underline(true, color: .black)
                    Button(analyticSettings.netTotal ? "Active" : "InActive") {
                        if analyticSettings.netTotal {
                            analyticSettings.netTotal = false
                        } else if toggledNum() < 4 {
                            analyticSettings.netTotal = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Total Count Analytic
                HStack (spacing: 10) {
                    Text("Total Count:")
                        .underline(true, color: .black)
                    Button(analyticSettings.totalCount ? "Active" : "InActive") {
                        if analyticSettings.totalCount {
                            analyticSettings.totalCount = false
                        } else if toggledNum() < 4 {
                            analyticSettings.totalCount = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for New Item Analytic
                HStack (spacing: 10) {
                    Text("New Item Percentage:")
                        .underline(true, color: .black)
                    Button(analyticSettings.newPercentage ? "Active" : "InActive") {
                        if analyticSettings.newPercentage {
                            analyticSettings.newPercentage = false
                        } else if toggledNum() < 4 {
                            analyticSettings.newPercentage = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Used Item Analytic
                HStack (spacing: 10) {
                    Text("Used Item Percentage:")
                        .underline(true, color: .black)
                    Button(analyticSettings.usedPercentage ? "Active" : "InActive") {
                        if analyticSettings.usedPercentage {
                            analyticSettings.usedPercentage = false
                        } else if toggledNum() < 4 {
                            analyticSettings.usedPercentage = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Average Item Analytic
                HStack (spacing: 10) {
                    Text("Average Item:")
                        .underline(true, color: .black)
                    Button(analyticSettings.averagePricing ? "Active" : "InActive") {
                        if analyticSettings.averagePricing {
                            analyticSettings.averagePricing = false
                        } else if toggledNum() < 4 {
                            analyticSettings.averagePricing = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Price Range Analytic
                HStack (spacing: 10) {
                    Text("Price Range:")
                        .underline(true, color: .black)
                    Button(analyticSettings.priceScaling ? "Active" : "InActive") {
                        if analyticSettings.priceScaling {
                            analyticSettings.priceScaling = false
                        } else if toggledNum() < 4 {
                            analyticSettings.priceScaling = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Highest Priced Analytic
                HStack (spacing: 10) {
                    Text("Highest Priced:")
                        .underline(true, color: .black)
                    Button(analyticSettings.highestPriced ? "Active" : "InActive") {
                        if analyticSettings.highestPriced {
                            analyticSettings.highestPriced = false
                        } else if toggledNum() < 4 {
                            analyticSettings.highestPriced = true
                        }
                        reload()
                    }
                    Spacer()
                }
                
                
                // HStack for Lowest Priced Analytic
                HStack (spacing: 10) {
                    Text("Lowest Priced:")
                        .underline(true, color: .black)
                    Button(analyticSettings.lowestPriced ? "Active" : "InActive") {
                        if analyticSettings.lowestPriced {
                            analyticSettings.lowestPriced = false
                        } else if toggledNum() < 4 {
                            analyticSettings.lowestPriced = true
                        }
                        reload()
                    }
                    Spacer()
                }
            }
            .fontDesign(.rounded)
            .fontWeight(.bold)
            .padding(.horizontal)
        }
        
        Spacer()
    }
    
    
    // Helper Function: Reload Scene
    private func reload() {
        // Reload, catch error
        do {
            try viewContext.save()
        } catch {
            print("Settings Save Error: \(error)")
        }
    }
    
    
    // Helper Function: Check number of toggled analytics
    private func toggledNum() -> Int {
        var num : Int = 0
        
        // Go through all attributes checking if toggled
        if analyticSettings.averagePricing { num += 1}
        if analyticSettings.highestPriced { num += 1}
        if analyticSettings.lowestPriced { num += 1}
        if analyticSettings.netTotal { num += 1}
        if analyticSettings.newPercentage { num += 1}
        if analyticSettings.priceScaling { num += 1}
        if analyticSettings.totalCount { num += 1}
        if analyticSettings.usedPercentage { num += 1}
        
        return num
    }
}

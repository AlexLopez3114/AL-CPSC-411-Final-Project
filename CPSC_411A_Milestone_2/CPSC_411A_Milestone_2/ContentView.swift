//
//  ContentView.swift
//  CPSC_411A_Milestone_2
//
//  Created by csuftitan on 11/15/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    
    // Declare viewContext, utilized with CoreData
    @Environment(\.managedObjectContext) private var viewContext
    
    
    // Fetch the Minifigures from Core Data (Starter Code Reference)
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Minifigure.name, ascending: true)],
        animation: .default)
    private var minifigures: FetchedResults<Minifigure>
    
    
    // Fetch the Settings object from Core Data
    @FetchRequest(sortDescriptors: [], animation: .default)
    private var analyticSettings: FetchedResults<Analytics>
    
    
    // Declare a variable to not repopulate minifigures if empty
    @State private var initialLoad : Bool = false
    

    
    var body: some View {
        // NavigationView (11 SummaryView Reference)
        NavigationView {
            // General VStack containing Title, HStack of displayed info, List of Minifigure
            VStack (spacing: 30) {
                // Title
                Text("Minifigure Portfolio")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.indigo)
                    .underline(true, color: .black)
                
                
                // Display Vertical Stack of Settings, using Analytics entity
                VStack (alignment: .leading, spacing: 10) {
                    // Display Net total
                    if analyticSettings.first?.netTotal == true {
                        Text(String(format: "Net Total: $%.2f", calculateNet()))
                    }
                    
                    
                    // Display total Count
                    if analyticSettings.first?.totalCount == true {
                        Text(String(format: "Total Count: \(calculateCount())"))
                    }
                    
                    
                    // Display New Item Percentage
                    if analyticSettings.first?.newPercentage == true {
                        Text(String(format: "New Count: %.0f%%", calculateNew()))
                    }
                    
                    
                    // Display Used Item Percentage
                    if analyticSettings.first?.usedPercentage == true {
                        Text(String(format: "Used Count: %.0f%%", calculateUsed()))
                    }
                    
                    
                    // Display Average Item pricing
                    if analyticSettings.first?.averagePricing == true {
                        Text(String(format: "Avg Pricing: $%.2f", calculateAverage()))
                    }
                    
                    
                    // Display Price Range
                    if analyticSettings.first?.priceScaling == true {
                        Text(String(format: "Range: \(calculateRange())"))
                    }
                    
                    
                    // Display highest priced minifigure
                    if analyticSettings.first?.highestPriced == true {
                        Text("Highest: \(minifigures.isEmpty ? "Empty" : minifigures[Int(findHighest())].name ?? "Unlisted")")
                    }
                    
                    
                    // Display lowest priced minifigure
                    if analyticSettings.first?.lowestPriced == true {
                        Text("Lowest: \(minifigures.isEmpty ? "Empty" : minifigures[Int(findLowest())].name ?? "Unlisted")")
                    }
                }
                .font(.title3)
                .fontWeight(.bold)
                .underline(true, color: .green)
                .foregroundColor(.green)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                
                // Display the List of Minifigures (11 SummaryView Reference)
                List {
                    ForEach(minifigures) { minifigure in
                        // Navigate to MinifigureDetails
                        NavigationLink(destination: {
                            MinifigureDetails(minifigure: minifigure)
                        }) {
                            // Display only Minifigure name attribute
                            Text(minifigure.name ?? "Unlisted")
                                .fontWeight(.bold)
                        }
                    }
                    
                    // Press Delete Button (11 SummaryView Reference)
                    .onDelete(perform: deleteMinifigure)
                }
                
                
                
            }
            .padding(.vertical)
            .fontDesign(.rounded)
            .onAppear {
                loadDefault()
                // Utilize this to update the analytics
                viewContext.refreshAllObjects()
            }
            
            
            // 11 SummaryView Reference
            .toolbar {
                // Delete existing Minifigures
                ToolbarItem(placement: .navigationBarLeading){
                    EditButton()
                }
                
                
                // Travel to Create New Minifigure Scene
                ToolbarItem(placement: .navigationBarTrailing){
                    NavigationLink("Create", destination: {
                        MinifigureCreateModify(minifigure: nil)
                    })
                }
                
                
                // Travel to Analytic Settings Scene
                ToolbarItem(placement: .bottomBar){
                    /*
                    Protect against initial build & Reset
                    (Crashes since Analytics isn't created yet until onAppear)
                    */
                    if let passedSettings = analyticSettings.first {
                        NavigationLink("Settings", destination: {
                            AnalyticSettings(analyticSettings: passedSettings)
                        })
                    }
                }
            }
        }
    }
    
    
    // Helper Function: Find highest
    private func findHighest() -> Int64 {
        var index : Int64 = 0
        var bestIndex : Int64 = 0
        var highest : Double = 0.0
        
        // Locate highest pricing minifigure
        for minifigure in minifigures {
            if (minifigure.price > highest) {
                highest = minifigure.price
                bestIndex = index
            }
            index += 1
        }
        
        return bestIndex
    }
    
    
    // Helper Function: Find lowest
    private func findLowest() -> Int64 {
        var index : Int64 = 0
        var bestIndex : Int64 = 0
        // Default lowest to first entity
        var lowest : Double = minifigures[0].price
        
        // Locate highest pricing minifigure
        for minifigure in minifigures {
            if (minifigure.price < lowest) {
                lowest = minifigure.price
                bestIndex = index
            }
            index += 1
        }
        
        return bestIndex
    }
    
    
    // Helper Function: Calculate Range
    private func calculateRange() -> String {
        // Check if empty before calling helper functions
        if minifigures.isEmpty { return "Empty" }
        
        // Call the lowest and highest helper functions
        let lowest : Double = minifigures[Int(findLowest())].price
        let highest : Double = minifigures[Int(findHighest())].price
        
        // Convert to fit pricing format
        let stringLowest : String = String(format: "%.2f", lowest)
        let stringHighest : String = String(format: "%.2f", highest)
        
        // Check if only one minifigure, or all minifigures have matching prices
        if lowest == highest {
            return "$\(stringLowest)"
        }
        
        return "$\(stringLowest) - $\(stringHighest)"
    }
    
    
    // Helper Function: Calculate Net Total
    private func calculateNet() -> Double {
        var net : Double = 0.0
        
        // Loop adding (count * price)
        for minifigure in minifigures {
            let added = minifigure.price * Double(minifigure.count)
            net += added
        }
        
        return net
    }
    
    
    // Helper Function: Calculate Total Count
    private func calculateCount() -> Int64 {
        var count : Int64 = 0
        
        // Loop adding count
        for minifigure in minifigures {
            count += minifigure.count
        }
        
        return count
    }
    
    
    // Helper Function: Calculate New Item Percentage
    private func calculateNew() -> Double {
        // Call helper function to retrieve count
        let minifigureCount : Int64 = calculateCount()
        
        // Check if empty
        if (minifigureCount <= 0) { return 0.0 }
        
        var newCount : Int64 = 0
        
        // Loop checking condition, then adding count
        for minifigure in minifigures {
            if minifigure.condition == "new" {
                newCount += minifigure.count
            }
        }
        
        return (Double(newCount) / Double(minifigureCount)) * 100.0
    }
    
    
    // Helper Function: Calculate Used Item Percentage
    private func calculateUsed() -> Double {
        // Call helper function to retrieve count
        let minifigureCount : Int64 = calculateCount()
        
        // Check if empty
        if (minifigureCount <= 0) { return 0.0 }
        
        var usedCount : Int64 = 0
        
        // Loop checking condition, then adding count
        for minifigure in minifigures {
            if minifigure.condition == "used" {
                usedCount += minifigure.count
            }
        }
        
        return (Double(usedCount) / Double(minifigureCount)) * 100.0
    }
    
    
    // Helper Function: Calculate Average Item Pricing
    private func calculateAverage() -> Double {
        // Check if empty to prevent nan
        if (minifigures.isEmpty) { return 0.0 }
        
        var items : Int64 = 0
        
        // Loop getting total item count
        for minifigure in minifigures {
            items += minifigure.count
        }
        
        return (calculateNet() / Double(items))
    }
    
    
    // Helper Function: Delete Minifigure
    private func deleteMinifigure(at offsets: IndexSet) {
        // 11 SummaryView Reference
        for i in offsets {
            let minifigure = minifigures[i]
            viewContext.delete(minifigure)
        }
        
        
        // Reload, catch error
        do {
            try viewContext.save()
        } catch {
            print("Deletion Error: \(error)")
        }
    }
    
    
    // Helper Function: Load Default Minifigures
    private func loadDefault() {
        // Create a new default settings object
        if analyticSettings.isEmpty {
            // Only set averagePricing and netTotal toggled on
            let resetSettings = Analytics(context: viewContext)
            resetSettings.averagePricing = true
            resetSettings.highestPriced = false
            resetSettings.lowestPriced = false
            resetSettings.netTotal = true
            resetSettings.newPercentage = false
            resetSettings.priceScaling = false
            resetSettings.totalCount = false
            resetSettings.usedPercentage = false
            
            
            // Reload, catch error
            do {
                try viewContext.save()
            } catch {
                print("Loading Error Occurred: \(error)")
            }
        }
        
        
        // Populate minifigures with three temporary minifigures
        if minifigures.isEmpty && !(initialLoad) {
            // Populate first default minifigure
            let minifig1 = Minifigure(context: viewContext)
            minifig1.name = "Zelda"
            minifig1.price = 28.99
            minifig1.count = 1
            minifig1.condition = "new"
            minifig1.desc = "LEGO Deku Tree"
            
            
            // Populate second default minifigure
            let minifig2 = Minifigure(context: viewContext)
            minifig2.name = "Boba Fett"
            minifig2.price = 2210.41
            minifig2.count = 1
            minifig2.condition = "used"
            minifig2.desc = "Cloud City"
            
            
            // Populate third default minifigure
            let minifig3 = Minifigure(context: viewContext)
            minifig3.name = "Rosie"
            minifig3.price = 9.95
            minifig3.count = 1
            minifig3.condition = "new"
            minifig3.desc = "LEGO Animal Crossing"
            
            
            // Reload, catch error
            do {
                try viewContext.save()
            } catch {
                print("Loading Error Occurred: \(error)")
            }
        }
        
        // Set initial load to true, meaning already ran once
        initialLoad = true
    }
}

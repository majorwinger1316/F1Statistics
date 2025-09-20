//
//  F1StatsWidget.swift
//  F1StatsWidget
//
//  Created by Akshat Dutt Kaushik on 11/09/25.
//

import WidgetKit
import SwiftUI

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), topDriver: nil, flagImage: UIImage(named: "flag.fill"))
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        SimpleEntry(date: Date(), topDriver: nil, flagImage: UIImage(named: "flag.fill"))
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        do {
            let topDriver = try await getTopDriver()
            var flagImage: UIImage? = nil
            
            if let driver = topDriver?.driver {
                flagImage = try? await downloadFlagImage(for: driver)
                
                if flagImage == nil {
                    flagImage = UIImage(systemName: "flag.fill")
                }
            }
            
            let entry = SimpleEntry(date: Date(), topDriver: topDriver, flagImage: flagImage)
            let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
            
            return Timeline(entries: [entry], policy: .after(nextUpdate))
        } catch {
            print("❌ Timeline error: \(error.localizedDescription)")
            let entry = SimpleEntry(date: Date(),
                                  topDriver: nil,
                                  flagImage: UIImage(systemName: "flag.fill"))
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
            return Timeline(entries: [entry], policy: .after(nextUpdate))
        }
    }
    
    func getDriverStanding() async throws -> [DriverStanding] {
        let DriverStandingURL = "\(ApiEndpoint)\(DriverStandingsPath)"
        
        guard let url = URL(string: DriverStandingURL) else {
            throw F1Error.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw F1Error.responseError
        }
        
        do {
            let decoder = JSONDecoder()
            let standingsResponse = try decoder.decode(DriverStandingResponse.self, from: data)
            guard let standingsList = standingsResponse.mrData.standingsTable.standingsLists.first else {
                return []
            }
            
            return standingsList.driverStandings
        } catch {
            throw F1Error.invalidData
        }
    }
    
    func getTopDriver() async throws -> DriverStanding? {
        let standing = try await getDriverStanding()
        print("Driver Standings: \(standing)")
        
        if let topDriver = standing.first(where: { $0.position == "1" }) {
            if let flagURL = topDriver.driver.flagURL {
                print("Top driver flag URL: \(flagURL)")
            }
            return topDriver
        }
        return nil
    }
    
    func downloadFlagImage(for driver: Driver) async throws -> UIImage? {
        guard let flagURL = driver.flagURL else {
            print("❌ No flag URL for driver: \(driver.nationality)")
            return nil
        }
        
        print("🌐 Downloading flag from: \(flagURL.absoluteString)")

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 10
        
        let session = URLSession(configuration: configuration)
        
        do {
            let (data, response) = try await session.data(from: flagURL)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("❌ HTTP Error: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
                return nil
            }
            
            guard let image = UIImage(data: data) else {
                print("❌ Failed to create image from data")
                return nil
            }
            
            print("✅ Successfully downloaded flag image")
            return image
        } catch {
            print("❌ Download error: \(error.localizedDescription)")
            return nil
        }
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let topDriver: DriverStanding?
    let flagImage: UIImage?
}

struct F1StatsWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        ZStack {
            VStack {
                HStack(spacing: 10){
                    if let flagImage = entry.flagImage {
                        Image(uiImage: flagImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 30)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    } else {
                        Image(systemName: "flag.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                            .frame(width: 40, height: 30)
                    }
                    
                    Text(entry.topDriver?.driver.code ?? "NA")
                        .font(.title)
                        .fontWeight(.black)
                        .foregroundStyle(Color.orange)
                }
                HStack{
                    VStack(alignment: .leading){
                        Text("Position: ")
                            .foregroundStyle(Color.gray)
                        
                        Text("Points: ")
                            .foregroundStyle(Color.gray)
                        
                        Text("Wins: ")
                            .foregroundStyle(Color.gray)
                    }
                    
                    VStack(alignment: .leading){
                        Text("\(entry.topDriver?.position ?? "NA")")
                            .foregroundStyle(Color.white)
                        
                        Text("\(entry.topDriver?.points ?? "NA")")
                            .foregroundStyle(Color.white)
                        
                        Text("\(entry.topDriver?.wins ?? "NA")")
                            .foregroundStyle(Color.white)
                    }
                }
            }
        }
    }
}

struct F1StatsWidget: Widget {
    let kind: String = "F1StatsWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            F1StatsWidgetEntryView(entry: entry)
                .containerBackground(.ultraThinMaterial, for: .widget)
        }
    }
}

#Preview(as: .systemSmall) {
    F1StatsWidget()
} timeline: {
    SimpleEntry(date: .now, topDriver: DriverStanding.mock, flagImage: UIImage(named: "flag.fill"))
}

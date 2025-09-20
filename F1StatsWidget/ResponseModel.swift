//
//  ResponseModel.swift
//  F1StatisticsWidget
//
//  Created by Akshat Dutt Kaushik on 12/09/25.
//

import Foundation

struct DriverStandingResponse: Codable {
    let mrData: MRData
    
    enum CodingKeys: String, CodingKey {
        case mrData = "MRData"
    }
}

struct MRData: Codable {
    let standingsTable: StandingsTable
    
    enum CodingKeys: String, CodingKey {
        case standingsTable = "StandingsTable"
    }
}

struct StandingsTable: Codable {
    let season: String
    let round: String
    let standingsLists: [StandingsList]

    enum CodingKeys: String, CodingKey {
        case season, round
        case standingsLists = "StandingsLists"
    }
}

struct StandingsList: Codable {
    let season: String
    let round: String
    let driverStandings: [DriverStanding]

    enum CodingKeys: String, CodingKey {
        case season, round
        case driverStandings = "DriverStandings"
    }
}

struct DriverStanding: Codable {
    let position: String
    let points: String
    let wins: String
    let driver: Driver
    let constructors: [Constructor]
    
    enum CodingKeys: String, CodingKey {
        case position, points, wins
        case driver = "Driver"
        case constructors = "Constructors"
    }
}

struct Driver: Codable {
    let driverId: String
    let permanentNumber: String?
    let code: String?
    let url: String
    let givenName: String
    let familyName: String
    let dateOfBirth: String
    let nationality: String
    
    var nationalityCode: String {
        let countryCodes: [String: String] = [
            "Australian": "AU",
            "American": "US",
            "Indian": "IN",
            "British": "GB",
            "Canadian": "CA",
            "French": "FR",
            "German": "DE",
            "Japanese": "JP",
            "Chinese": "CN",
            "Brazilian": "BR",
            "Dutch": "NL",
            "Monegasque": "MC",
            "Thai": "TH",
            "Italian": "IT",
            "Spanish": "ES",
            "New Zealander": "NZ",
            "Argentine": "AR"
        ]
        return countryCodes[nationality] ?? "UN"
    }
    
    var flagURL: URL? {
        let flagCode = nationalityCode
        return URL(string: "https://flagsapi.com/\(flagCode)/shiny/64.png")
    }
}

struct Constructor: Codable {
    let constructorId: String
    let url: String
    let name: String
    let nationality: String
}

extension DriverStanding {
    static var mock: DriverStanding {
        DriverStanding(
            position: "1",
            points: "324",
            wins: "7",
            driver: Driver(
                driverId: "piastri",
                permanentNumber: "81",
                code: "PIA",
                url: "http://en.wikipedia.org/wiki/Oscar_Piastri",
                givenName: "Oscar",
                familyName: "Piastri",
                dateOfBirth: "2001-04-06",
                nationality: "Australian"
            ),
            constructors: [
                Constructor(
                    constructorId: "mclaren",
                    url: "http://en.wikipedia.org/wiki/McLaren",
                    name: "McLaren",
                    nationality: "British"
                )
            ]
        )
    }
}

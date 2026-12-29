import Foundation

/// A row in the timezone picker: a city and the timezone it uses.
struct TimezoneOption: Identifiable, Hashable {
    let city: String
    let identifier: String

    var id: String { "\(city)|\(identifier)" }
}

/// Every timezone macOS knows, plus major cities that have no identifier of their own
/// (e.g. Mumbai, which uses Asia/Calcutta).
enum TimezoneCatalog {
    static let all: [TimezoneOption] = {
        let system = TimeZone.knownTimeZoneIdentifiers.map(systemOption)
        let extra = extraCities.flatMap { identifier, cities in
            cities.map { TimezoneOption(city: $0, identifier: identifier) }
        }
        return (system + extra).sorted { ($0.city, $0.identifier) < ($1.city, $1.identifier) }
    }()

    /// The picker row that represents a saved timezone identifier.
    static func option(for identifier: String) -> TimezoneOption {
        all.first { $0 == systemOption(identifier) }
            ?? all.first { $0.identifier == identifier }
            ?? systemOption(identifier)
    }

    /// Matches city names and identifiers, ignoring case, accents and punctuation.
    /// Cities that start with the query come first.
    static func search(_ query: String) -> [TimezoneOption] {
        let query = normalize(query)
        guard !query.isEmpty else { return all }

        let matches = all.filter {
            normalize($0.city).contains(query) || normalize($0.identifier).contains(query)
        }
        let startsWithQuery = { (option: TimezoneOption) in normalize(option.city).hasPrefix(query) }
        return matches.filter(startsWithQuery) + matches.filter { !startsWithQuery($0) }
    }

    /// "America/New_York" → New York
    private static func systemOption(_ identifier: String) -> TimezoneOption {
        let city = identifier.split(separator: "/").last.map(String.init) ?? identifier
        return TimezoneOption(city: city.replacingOccurrences(of: "_", with: " "), identifier: identifier)
    }

    private static func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "[.,'’]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[_\\-\\s]+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
    }

    private static let extraCities: [String: [String]] = [
        "UTC": ["UTC"],

        // North America
        "America/Los_Angeles": ["San Francisco", "San Diego", "San Jose, California", "Sacramento", "Oakland",
                                "Seattle", "Portland", "Las Vegas"],
        "America/Denver": ["Salt Lake City", "Albuquerque", "Santa Fe", "Colorado Springs", "El Paso"],
        "America/Phoenix": ["Tucson"],
        "America/Chicago": ["Dallas", "Houston", "Austin", "San Antonio", "Fort Worth", "Minneapolis", "St. Louis",
                            "Kansas City", "New Orleans", "Nashville", "Memphis", "Milwaukee", "Oklahoma City", "Omaha"],
        "America/New_York": ["Washington, D.C.", "Boston", "Philadelphia", "Miami", "Atlanta", "Orlando", "Tampa",
                             "Jacksonville", "Charlotte", "Raleigh", "Baltimore", "Pittsburgh", "Cleveland",
                             "Columbus", "Cincinnati", "Buffalo"],
        "America/Toronto": ["Ottawa", "Quebec City", "Hamilton"],
        "America/Edmonton": ["Calgary"],
        "America/Vancouver": ["Victoria"],
        "America/Mexico_City": ["Guadalajara", "Puebla"],

        // Central & South America, Caribbean
        "America/Costa_Rica": ["San Jose, Costa Rica"],
        "America/Puerto_Rico": ["San Juan, Puerto Rico"],
        "America/Jamaica": ["Kingston"],
        "America/Sao_Paulo": ["Rio de Janeiro", "Brasilia", "Belo Horizonte", "Curitiba", "Porto Alegre"],
        "America/Argentina/Buenos_Aires": ["Rosario"],
        "America/Bogota": ["Medellin", "Cali", "Cartagena"],
        "America/Guayaquil": ["Quito"],
        "America/Santiago": ["Valparaiso"],
        "America/Lima": ["Cusco"],

        // Europe
        "Europe/London": ["Manchester", "Birmingham", "Edinburgh", "Glasgow", "Liverpool", "Leeds", "Bristol",
                          "Cambridge", "Oxford", "Cardiff", "Belfast"],
        "Europe/Dublin": ["Cork"],
        "Europe/Paris": ["Lyon", "Marseille", "Toulouse", "Nice", "Bordeaux", "Lille", "Nantes", "Strasbourg",
                         "Montpellier", "Rennes"],
        "Europe/Madrid": ["Barcelona", "Valencia", "Seville", "Malaga", "Bilbao"],
        "Europe/Lisbon": ["Porto"],
        "Europe/Berlin": ["Munich", "Hamburg", "Frankfurt", "Cologne", "Stuttgart", "Dusseldorf", "Leipzig", "Dresden"],
        "Europe/Rome": ["Milan", "Naples", "Turin", "Florence", "Venice", "Bologna"],
        "Europe/Zurich": ["Geneva", "Bern", "Basel", "Lausanne"],
        "Europe/Amsterdam": ["Rotterdam", "The Hague", "Utrecht", "Eindhoven"],
        "Europe/Brussels": ["Antwerp", "Ghent", "Bruges"],
        "Europe/Vienna": ["Salzburg", "Graz"],
        "Europe/Warsaw": ["Krakow", "Gdansk", "Wroclaw"],
        "Europe/Prague": ["Brno"],
        "Europe/Stockholm": ["Gothenburg", "Malmo"],
        "Europe/Oslo": ["Bergen"],
        "Europe/Copenhagen": ["Aarhus"],
        "Europe/Helsinki": ["Tampere"],
        "Europe/Athens": ["Thessaloniki"],
        "Europe/Istanbul": ["Ankara", "Izmir", "Antalya"],
        "Europe/Moscow": ["Saint Petersburg"],
        "Europe/Kyiv": ["Lviv", "Odesa", "Kharkiv"],

        // Africa
        "Africa/Casablanca": ["Rabat", "Marrakesh", "Fez", "Tangier"],
        "Africa/Algiers": ["Oran"],
        "Africa/Tunis": ["Sfax", "Sousse"],
        "Africa/Cairo": ["Alexandria", "Giza"],
        "Africa/Lagos": ["Abuja"],
        "Africa/Douala": ["Yaounde"],
        "Africa/Nairobi": ["Mombasa"],
        "Africa/Johannesburg": ["Cape Town", "Durban", "Pretoria"],

        // Middle East
        "Asia/Dubai": ["Abu Dhabi", "Sharjah"],
        "Asia/Qatar": ["Doha"],
        "Asia/Bahrain": ["Manama"],
        "Asia/Kuwait": ["Kuwait City"],
        "Asia/Riyadh": ["Jeddah", "Mecca", "Medina", "Dammam"],
        "Asia/Jerusalem": ["Tel Aviv", "Haifa"],
        "Asia/Tehran": ["Isfahan", "Mashhad"],
        "Asia/Baghdad": ["Basra", "Erbil"],

        // Asia
        "Asia/Calcutta": ["Kolkata", "Mumbai", "New Delhi", "Bangalore", "Bengaluru", "Chennai", "Hyderabad", "Pune",
                          "Ahmedabad", "Jaipur", "Kochi", "Goa"],
        "Asia/Karachi": ["Islamabad", "Lahore"],
        "Asia/Dhaka": ["Chittagong"],
        "Asia/Almaty": ["Astana"],
        "Asia/Shanghai": ["Beijing", "Shenzhen", "Guangzhou", "Chengdu", "Hangzhou", "Wuhan", "Nanjing", "Tianjin",
                          "Xi'an"],
        "Asia/Tokyo": ["Osaka", "Kyoto", "Yokohama", "Nagoya", "Sapporo", "Fukuoka", "Kobe", "Hiroshima"],
        "Asia/Seoul": ["Busan", "Incheon"],
        "Asia/Taipei": ["Kaohsiung", "Taichung"],
        "Asia/Ho_Chi_Minh": ["Hanoi", "Da Nang", "Saigon"],
        "Asia/Bangkok": ["Chiang Mai", "Phuket"],
        "Asia/Phnom_Penh": ["Siem Reap"],
        "Asia/Kuala_Lumpur": ["Penang", "Johor Bahru"],
        "Asia/Jakarta": ["Bandung", "Surabaya"],
        "Asia/Makassar": ["Bali", "Denpasar"],
        "Asia/Manila": ["Cebu", "Davao", "Quezon City"],

        // Oceania
        "Australia/Sydney": ["Canberra", "Newcastle", "Wollongong"],
        "Australia/Melbourne": ["Geelong"],
        "Australia/Brisbane": ["Gold Coast", "Cairns"],
        "Australia/Darwin": ["Alice Springs"],
        "Pacific/Auckland": ["Wellington", "Christchurch", "Queenstown"],
    ]
}

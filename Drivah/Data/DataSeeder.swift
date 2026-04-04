//
//  DataSeeder.swift
//  Drivah
//

import Foundation
import SwiftData

// A pure static utility — no state, no lifecycle, just a function you call once.
// This is equivalent to a seed script in a Node/Express project (e.g. `npm run seed`),
// except it runs inside the app on first launch.
struct DataSeeder {

    // UserDefaults is iOS's key-value store for small, non-sensitive preferences.
    // Think of it like localStorage in the browser. We use it here to gate the
    // seed so it only runs once, even across app restarts.
    static let seededKey = "drivah_has_seeded_v1"

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        let categories = makeCategories()
        for category in categories {
            context.insert(category)
        }

        // try? is Swift's way of calling a throwing function and discarding the error.
        // For a seed operation this is acceptable — if it fails, the guard above
        // will let it retry next launch.
        try? context.save()

        UserDefaults.standard.set(true, forKey: seededKey)
    }

    // MARK: - Private builders

    private static func makeCategories() -> [Category] {
        [
            makeSpeedLimits(),
            makeSigns(),
            makeRightOfWay(),
            makeParking(),
            makeSaskatoonSpecific(),
        ]
    }

    // MARK: Speed Limits

    private static func makeSpeedLimits() -> Category {
        let category = Category(name: "Speed Limits", icon: "speedometer", colorHex: "#E74C3C", order: 0)
        category.rules = [
            RoadRule(
                question: "What is the default speed limit in a residential area in Saskatchewan?",
                answer: "50 km/h",
                explanation: "Unless posted otherwise, the default speed limit on roads in residential areas across Saskatchewan is 50 km/h. Always watch for posted signs that may lower this.",
                choices: ["40 km/h", "50 km/h", "60 km/h", "70 km/h"]
            ),
            RoadRule(
                question: "What is the typical speed limit on Saskatchewan highways outside of cities?",
                answer: "100 km/h",
                explanation: "Most rural highways in Saskatchewan have a posted limit of 100 km/h. Some sections may be posted at 110 km/h. Always obey the posted sign.",
                choices: ["80 km/h", "90 km/h", "100 km/h", "110 km/h"]
            ),
            RoadRule(
                question: "What is the speed limit in a school zone when children are present?",
                answer: "30 km/h",
                explanation: "School zones in Saskatchewan reduce to 30 km/h when children are present, typically on school days between 8am–5pm. Fines in school zones are doubled.",
                choices: ["20 km/h", "30 km/h", "40 km/h", "50 km/h"]
            ),
            RoadRule(
                question: "What is the speed limit in a playground zone?",
                answer: "30 km/h",
                explanation: "Playground zones are 30 km/h from sunrise to sunset, year-round. Unlike school zones these are not time-restricted to school hours.",
                choices: ["15 km/h", "20 km/h", "30 km/h", "40 km/h"]
            ),
            RoadRule(
                question: "What is the minimum speed you must maintain on a freeway in Saskatchewan?",
                answer: "60 km/h",
                explanation: "Driving too slowly on a freeway is dangerous and illegal. You must maintain at least 60 km/h unless traffic or conditions prevent it.",
                choices: ["40 km/h", "50 km/h", "60 km/h", "70 km/h"]
            ),
        ]
        return category
    }

    // MARK: Signs

    private static func makeSigns() -> Category {
        let category = Category(name: "Road Signs", icon: "exclamationmark.triangle.fill", colorHex: "#F39C12", order: 1)
        category.rules = [
            RoadRule(
                question: "What does a red octagon sign always mean?",
                answer: "Stop",
                explanation: "The red octagon is universally reserved for STOP signs in Canada. You must come to a complete stop before the stop line, crosswalk, or intersection.",
                choices: ["Yield", "Stop", "Do not enter", "Wrong way"]
            ),
            RoadRule(
                question: "What shape is a yield sign in Canada?",
                answer: "Downward-pointing triangle",
                explanation: "Yield signs are inverted (downward-pointing) triangles with a red border. You must slow down and give way to traffic already in the intersection or roadway.",
                choices: ["Circle", "Diamond", "Downward-pointing triangle", "Pentagon"]
            ),
            RoadRule(
                question: "What does a diamond-shaped sign indicate?",
                answer: "Warning",
                explanation: "Diamond (square rotated 45°) shaped signs are warning signs in Canada. They alert you to upcoming hazards like curves, intersections, or pedestrian crossings.",
                choices: ["Regulatory", "Warning", "Information", "Construction"]
            ),
            RoadRule(
                question: "What does a sign with a red circle and a line through it mean?",
                answer: "The action shown is prohibited",
                explanation: "A red circle with a diagonal slash (prohibition sign) means the action depicted inside is not permitted. For example, a left arrow with this sign means no left turns.",
                choices: ["The action is mandatory", "The action is recommended", "The action is prohibited", "Caution required"]
            ),
            RoadRule(
                question: "What colour are regulatory signs in Canada?",
                answer: "White with black text",
                explanation: "Regulatory signs — which set the rules of the road — are white with black text and symbols. Speed limit signs, no-parking signs, and turn restriction signs are all this colour.",
                choices: ["Yellow with black text", "Green with white text", "White with black text", "Blue with white text"]
            ),
        ]
        return category
    }

    // MARK: Right of Way

    private static func makeRightOfWay() -> Category {
        let category = Category(name: "Right of Way", icon: "arrow.triangle.branch", colorHex: "#27AE60", order: 2)
        category.rules = [
            RoadRule(
                question: "At a four-way stop, who goes first?",
                answer: "The driver who arrived first",
                explanation: "At a four-way stop, the first vehicle to come to a complete stop goes first. If two vehicles arrive at the same time, the vehicle on the right has the right of way.",
                choices: ["The driver on the left", "The driver who arrived first", "The driver going straight", "The largest vehicle"]
            ),
            RoadRule(
                question: "When turning left at a green light, who has the right of way?",
                answer: "Oncoming traffic going straight",
                explanation: "A green light does not grant right of way when turning left. You must yield to oncoming vehicles going straight and to pedestrians crossing the street you're turning into.",
                choices: ["You do, because the light is green", "Oncoming traffic going straight", "Pedestrians only", "Nobody — it's first come first served"]
            ),
            RoadRule(
                question: "Who has the right of way when a pedestrian is crossing at a marked crosswalk?",
                answer: "The pedestrian",
                explanation: "Pedestrians in a marked crosswalk always have the right of way. You must stop and wait until they have completely crossed the lane you are driving in.",
                choices: ["The driver", "The pedestrian", "Whoever arrived first", "The driver if no traffic light is present"]
            ),
            RoadRule(
                question: "When merging onto a highway, who has the right of way?",
                answer: "Traffic already on the highway",
                explanation: "Vehicles on the highway have the right of way. You must adjust your speed on the acceleration lane to safely merge into a gap — not force other drivers to move over.",
                choices: ["The merging vehicle", "Traffic already on the highway", "The faster vehicle", "The vehicle on the right"]
            ),
            RoadRule(
                question: "At an uncontrolled intersection, who has the right of way?",
                answer: "The vehicle on the right",
                explanation: "At an intersection with no signs or signals, yield to the vehicle approaching from your right. If you arrive at the same time, the vehicle on the right goes first.",
                choices: ["The vehicle on the left", "The vehicle on the right", "The vehicle going straight", "The first vehicle to arrive"]
            ),
        ]
        return category
    }

    // MARK: Parking

    private static func makeParking() -> Category {
        let category = Category(name: "Parking Rules", icon: "parkingsign.circle.fill", colorHex: "#2980B9", order: 3)
        category.rules = [
            RoadRule(
                question: "How far from a fire hydrant must you park in Saskatchewan?",
                answer: "3 metres (10 feet)",
                explanation: "You must leave at least 3 metres clear on either side of a fire hydrant. Blocking a hydrant can delay emergency response and carries a significant fine.",
                choices: ["1 metre", "3 metres (10 feet)", "5 metres", "10 metres"]
            ),
            RoadRule(
                question: "How far from an intersection must you park?",
                answer: "5 metres",
                explanation: "You must not park within 5 metres of an intersection. This keeps sightlines clear for drivers and pedestrians at corners.",
                choices: ["3 metres", "5 metres", "7 metres", "10 metres"]
            ),
            RoadRule(
                question: "What does a yellow curb indicate?",
                answer: "No parking",
                explanation: "A yellow-painted curb means no parking at any time. It is often used in front of fire stations, bus stops, and loading zones.",
                choices: ["Short-term parking only", "Loading zone", "No parking", "Permit parking"]
            ),
            RoadRule(
                question: "When parking on a hill facing downhill, which way should you turn your wheels?",
                answer: "Toward the curb",
                explanation: "When parked facing downhill, turn your wheels toward the curb. If the brakes fail, the curb stops the car from rolling into traffic.",
                choices: ["Away from the curb", "Toward the curb", "Straight ahead", "Doesn't matter"]
            ),
            RoadRule(
                question: "Can you park in front of a driveway?",
                answer: "No",
                explanation: "Parking in front of a driveway — including your own — is illegal in Saskatchewan as it blocks access for vehicles and emergency services.",
                choices: ["Yes, briefly", "Yes, if it's your driveway", "No", "Yes, for up to 30 minutes"]
            ),
        ]
        return category
    }

    // MARK: Saskatoon Specific

    private static func makeSaskatoonSpecific() -> Category {
        let category = Category(name: "Saskatoon Rules", icon: "mappin.circle.fill", colorHex: "#8E44AD", order: 4)
        category.rules = [
            RoadRule(
                question: "What is the speed limit on Circle Drive (the ring road) in Saskatoon?",
                answer: "80 km/h",
                explanation: "Circle Drive is Saskatoon's ring road and has a posted speed limit of 80 km/h. Some sections may be reduced near intersections or construction zones.",
                choices: ["60 km/h", "70 km/h", "80 km/h", "100 km/h"],
                isSaskatoonSpecific: true
            ),
            RoadRule(
                question: "What is the speed limit on College Drive in Saskatoon?",
                answer: "60 km/h",
                explanation: "College Drive is a major arterial road in Saskatoon with a posted limit of 60 km/h. It connects the University of Saskatchewan area to the west side of the city.",
                choices: ["50 km/h", "60 km/h", "70 km/h", "80 km/h"],
                isSaskatoonSpecific: true
            ),
            RoadRule(
                question: "Are cyclists allowed to ride on sidewalks in Saskatoon?",
                answer: "Only if under 14 years old",
                explanation: "In Saskatoon, cyclists aged 14 and over must ride on the road, not the sidewalk. Those under 14 may use sidewalks. Cyclists must yield to pedestrians at all times.",
                choices: ["Yes, always", "No, never", "Only if under 14 years old", "Only on residential streets"],
                isSaskatoonSpecific: true
            ),
            RoadRule(
                question: "What must you do when a Saskatoon Transit bus signals to re-enter traffic?",
                answer: "Yield to the bus",
                explanation: "Under Saskatchewan law, drivers must yield to a transit bus that is signalling to pull out from a bus stop. This applies when the speed limit is 60 km/h or less.",
                choices: ["Maintain your speed", "Yield to the bus", "Flash your lights", "Change lanes if possible"],
                isSaskatoonSpecific: true
            ),
            RoadRule(
                question: "When are winter tires recommended in Saskatchewan?",
                answer: "October 1 to April 30",
                explanation: "SGI strongly recommends winter tires from October 1 to April 30. While not legally mandatory province-wide, some roads and bridges may be restricted during extreme weather.",
                choices: ["December 1 to February 28", "November 1 to March 31", "October 1 to April 30", "Only during snowfall"],
                isSaskatoonSpecific: true
            ),
        ]
        return category
    }
}

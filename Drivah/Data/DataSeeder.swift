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

    // Bumped to v5 — Road Sign Meanings category now uses sign images throughout.
    static let seededKey = "drivah_has_seeded_v5"

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        // Delete all existing categories first. The cascade delete rule on
        // Category.rules means all associated RoadRules are removed automatically.
        // This ensures old seed versions don't leave stale data behind.
        try? context.delete(model: Category.self)
        try? context.delete(model: RoadRule.self)
        try? context.save()

        let categories = makeCategories()
        for category in categories {
            context.insert(category)
        }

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
            makeRoadSignMeanings(),
            makeTrafficSignals(),
            makeDistractedDriving(),
            makeImpairedDriving(),
            makeSharingTheRoad(),
            makeWinterDriving(),
            makeGDLProgram(),
            makePassingAndLaneChanges(),
            makeSeatbeltsAndSafety(),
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
                explanation: "School zones in Saskatchewan reduce to 30 km/h when children are present, typically on school days. Fines in school zones are doubled.",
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
            RoadRule(
                question: "By how much does the fine for speeding multiply when you exceed the posted limit past highway workers?",
                answer: "Three times",
                explanation: "The fine for speeding triples when travelling greater than the posted speed limit past workers, identified by a traffic control person, survey crew or highway workers sign within 3 km.",
                choices: ["Two times", "Three times", "Four times", "Five times"]
            ),
            RoadRule(
                question: "What is the maximum speed at which you must pass a stopped snow plow or highway equipment with flashing blue and amber warning lights?",
                answer: "60 km/h",
                explanation: "Drivers must slow to 60 km/h when passing snow plows or other highway equipment that are stopped on the highway with blue and amber warning lights flashing.",
                choices: ["40 km/h", "50 km/h", "60 km/h", "80 km/h"]
            ),
            RoadRule(
                question: "At what speed must you pass an emergency vehicle stopped on the highway with its emergency lights operating?",
                answer: "60 km/h",
                explanation: "When an emergency vehicle is stopped on the highway with its emergency lights in operation, you must slow down to 60 km/h when passing it.",
                choices: ["30 km/h", "50 km/h", "60 km/h", "80 km/h"]
            ),
            RoadRule(
                question: "How far in advance must you signal before turning at speeds under 60 km/h?",
                answer: "At least 30 m",
                explanation: "A good rule when driving at speeds under 60 km/h is to signal at least 30 m before turning. At higher speeds, signal at least 150 m from the corner.",
                choices: ["15 m", "30 m", "50 m", "100 m"]
            ),
        ]
        return category
    }

    // MARK: Road Signs

    private static func makeSigns() -> Category {
        let category = Category(name: "Road Signs", icon: "exclamationmark.triangle.fill", colorHex: "#F39C12", order: 1)
        category.rules = [
            RoadRule(
                question: "What does this sign mean?",
                answer: "Stop — come to a complete stop",
                explanation: "The red octagon is universally reserved for STOP signs. You must come to a complete stop before the stop line, crosswalk, or intersection and proceed only when safe.",
                choices: ["Yield to oncoming traffic", "Stop — come to a complete stop", "Do not enter this road", "Slow down ahead"],
                imageName: "sign_stop"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Yield — slow down and give way",
                explanation: "At a yield sign you must slow down and give the right of way to traffic already in the intersection. Stop completely if necessary.",
                choices: ["Stop completely", "Yield — slow down and give way", "Merge with traffic", "Speed up to match traffic"],
                imageName: "sign_yield"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Do not enter",
                explanation: "You must not enter this road. This sign is commonly placed at exit ramps and on one-way streets to prevent drivers from going the wrong way.",
                choices: ["Road closed ahead", "Do not enter", "No parking", "Wrong way — turn around"],
                imageName: "sign_no_entry"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "No left turn permitted",
                explanation: "Left turns are prohibited at this intersection. Look for time-restricted versions that only prohibit left turns during certain hours.",
                choices: ["Left lane closed", "No left turn permitted", "One way to the left", "Merge left"],
                imageName: "sign_no_left_turn"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "No U-turn permitted",
                explanation: "U-turns are prohibited at this location. Even where not posted, U-turns are illegal wherever they create a hazard.",
                choices: ["No left turn", "Roundabout ahead", "No U-turn permitted", "Keep right"],
                imageName: "sign_no_u_turn"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "School zone — reduce speed to 30 km/h",
                explanation: "The pentagon shape is unique to school zone signs. Speed reduces to 30 km/h when children are present, typically on school days.",
                choices: ["Playground zone ahead", "School zone — reduce speed to 30 km/h", "Pedestrian crossing ahead", "Children crossing — stop"],
                imageName: "sign_school_zone"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Railway crossing ahead",
                explanation: "A railway track crosses the road ahead. Slow down, look and listen for trains in both directions before crossing.",
                choices: ["Road narrows ahead", "Railway crossing ahead", "Level road surface", "Intersection ahead"],
                imageName: "sign_railway_crossing"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Slippery road surface",
                explanation: "The road surface may be slippery, especially when wet or icy. Reduce your speed and increase your following distance.",
                choices: ["Curve ahead", "Slippery road surface", "Bumpy road ahead", "Steep hill — use low gear"],
                imageName: "sign_slippery_road"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Pedestrian crosswalk ahead",
                explanation: "A crosswalk is ahead. You must stop and yield to pedestrians who are in or entering the crosswalk.",
                choices: ["Playground zone", "Pedestrian crosswalk ahead", "School zone ahead", "Bicycle crossing"],
                imageName: "sign_pedestrian_crossing"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Road curves ahead — slow down",
                explanation: "The road curves in the direction shown. Reduce your speed before entering the curve — braking mid-curve is dangerous.",
                choices: ["Road curves ahead — slow down", "Winding road for several kilometres", "Sharp turn — use low gear", "Merge lane ahead"],
                imageName: "sign_curve_ahead"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Animal crossing — watch for wildlife",
                explanation: "Wild animals frequently cross this section of road. Reduce speed and scan the roadside, especially at dawn and dusk.",
                choices: ["Farm equipment ahead", "Animal crossing — watch for wildlife", "Zoo nearby", "Cattle on road"],
                imageName: "sign_animal_crossing"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Divided highway begins — keep right",
                explanation: "The road ahead is divided by a median. Stay to the right of the median and watch for traffic entering from the left.",
                choices: ["Two-way traffic ahead", "Divided highway begins — keep right", "Road merges ahead", "Lane ends"],
                imageName: "sign_divided_highway_begins"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Pavement ends ahead",
                explanation: "The paved surface ends ahead and the road becomes gravel or dirt. Reduce speed before the surface change as gravel requires more stopping distance.",
                choices: ["Road closed ahead", "Pavement ends ahead", "Rough road surface", "Construction zone begins"],
                imageName: "sign_pavement_ends"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Traffic signals ahead",
                explanation: "A set of traffic lights is ahead. Be prepared to stop. This sign is used where signals may not be visible until you are too close to stop safely.",
                choices: ["Intersection ahead", "Traffic signals ahead", "Controlled railway crossing", "Emergency vehicle station"],
                imageName: "sign_traffic_signal"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "No passing zone",
                explanation: "You may not pass other vehicles in this zone. This sign is paired with a solid yellow centre line on the road surface.",
                choices: ["Passing permitted here", "No passing zone", "Slow vehicle turnout", "Keep right of median"],
                imageName: "sign_no_passing"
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
                explanation: "A green light does not grant right of way when turning left. You must yield to oncoming vehicles going straight and to pedestrians crossing the street you are turning into.",
                choices: ["You do, because the light is green", "Oncoming traffic going straight", "Pedestrians only", "Nobody -- it is first come first served"]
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
                explanation: "Vehicles on the highway have the right of way. You must adjust your speed on the acceleration lane to safely merge into a gap -- not force other drivers to move over.",
                choices: ["The merging vehicle", "Traffic already on the highway", "The faster vehicle", "The vehicle on the right"]
            ),
            RoadRule(
                question: "At an uncontrolled intersection, who has the right of way?",
                answer: "The vehicle on the right",
                explanation: "At an intersection with no signs or signals, yield to the vehicle approaching from your right. If you arrive at the same time, the vehicle on the right goes first.",
                choices: ["The vehicle on the left", "The vehicle on the right", "The vehicle going straight", "The first vehicle to arrive"]
            ),
            RoadRule(
                question: "When entering a provincial highway from any other road, who has the right of way?",
                answer: "Vehicles on the provincial highway",
                explanation: "When entering a provincial highway from any other road, you must yield the right of way to any vehicles travelling on the provincial highway and to any pedestrian closely approaching the intersection.",
                choices: ["The vehicle entering the highway", "Vehicles on the provincial highway", "The faster vehicle", "Whoever signals first"]
            ),
            RoadRule(
                question: "In a roundabout, who must yield?",
                answer: "Traffic entering the roundabout must yield to traffic already in it",
                explanation: "In a roundabout, traffic entering must yield to traffic already circulating inside. The vehicle on the right (inside the roundabout) has priority over vehicles entering.",
                choices: ["Traffic in the roundabout must yield to entering traffic", "Traffic entering the roundabout must yield to traffic already in it", "The larger vehicle always yields", "Whoever arrives first has priority"]
            ),
            RoadRule(
                question: "At an intersection with a yield sign, what must you do?",
                answer: "Reduce speed and yield to any approaching traffic; stop if necessary",
                explanation: "A yield sign means you must reduce speed when approaching an intersection, give right of way, and stop if necessary if any other traffic is in or closely approaching the intersection.",
                choices: ["Come to a full stop before proceeding", "Reduce speed and yield to any approaching traffic; stop if necessary", "Proceed if no vehicle is directly in front of you", "Slow to 30 km/h and continue"]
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
                choices: ["Away from the curb", "Toward the curb", "Straight ahead", "It does not matter"]
            ),
            RoadRule(
                question: "Can you park in front of a driveway?",
                answer: "No",
                explanation: "Parking in front of a driveway is illegal in Saskatchewan as it blocks access for vehicles and emergency services.",
                choices: ["Yes, briefly", "Yes, if it is your own driveway", "No", "Yes, for up to 30 minutes"]
            ),
            RoadRule(
                question: "How far from a stop sign must you stay when parking on a rural road or highway at night?",
                answer: "30 metres",
                explanation: "When stopping on a rural road or highway you must be 30 m (98 ft.) away from any vehicle stopped on the opposite side. Vehicles stopped at night must be marked with flares, hazard lights or reflectors.",
                choices: ["10 metres", "20 metres", "30 metres", "50 metres"]
            ),
            RoadRule(
                question: "When parking on a hill facing uphill with a curb, which way should you turn your wheels?",
                answer: "Away from the curb",
                explanation: "When parked facing uphill with a curb, turn your wheels away from the curb. If the brakes fail, the front tire will catch the curb and prevent the car from rolling back into traffic.",
                choices: ["Away from the curb", "Toward the curb", "Straight ahead", "It does not matter"]
            ),
            RoadRule(
                question: "What must vehicles stopped on rural roads or highways at night display?",
                answer: "Flares, hazard lights or reflectors",
                explanation: "Vehicles stopped on rural roads or highways at night must be marked with flares, hazard lights or reflectors to warn approaching traffic of the obstruction.",
                choices: ["Only headlights", "Flares, hazard lights or reflectors", "A flag or sign", "High-beam headlights"]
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
            RoadRule(
                question: "On which months do most collisions occur in Saskatchewan?",
                answer: "November and December",
                explanation: "November and December usually have the highest total number of collisions in Saskatchewan, corresponding with the onset of winter driving conditions.",
                choices: ["January and February", "March and April", "November and December", "August and September"],
                isSaskatoonSpecific: false
            ),
        ]
        return category
    }

    // MARK: Road Sign Meanings

    private static func makeRoadSignMeanings() -> Category {
        let category = Category(name: "Road Sign Meanings", icon: "signpost.right.fill", colorHex: "#D35400", order: 5)
        category.rules = [
            // Traffic signal behaviour questions — no image needed, these are about light states
            RoadRule(
                question: "What does a flashing red traffic light mean?",
                answer: "Stop, then proceed when safe",
                explanation: "A flashing red light has the same meaning as a stop sign. You must come to a complete stop and may proceed only when it is safe to do so.",
                choices: ["Slow down and yield", "Stop, then proceed when safe", "Proceed with caution without stopping", "Do not enter"]
            ),
            RoadRule(
                question: "What does a flashing amber (yellow) traffic light mean?",
                answer: "Proceed with caution",
                explanation: "A flashing amber light warns you to proceed with caution. It does not require you to stop, but you must be alert to hazards at or near the intersection.",
                choices: ["Stop immediately", "Proceed with caution", "Yield to all traffic", "Speed up to clear the intersection"]
            ),
            RoadRule(
                question: "What does a solid green arrow alongside a red light mean?",
                answer: "Proceed in the direction of the arrow after yielding",
                explanation: "You may proceed in the direction the arrow points, but only after yielding the right of way to any other vehicles and pedestrians already in the intersection.",
                choices: ["Stop and wait for a full green light", "Proceed in the direction of the arrow after yielding", "Turn without yielding since the arrow is green", "Treat it as a green light in all directions"]
            ),
            // Image-based sign recognition questions
            RoadRule(
                question: "What does this sign mean?",
                answer: "Yield — reduce speed and give right of way",
                explanation: "At a yield sign you must reduce speed and give the right of way to traffic already in or approaching the intersection. Stop completely if necessary.",
                choices: ["Stop completely before proceeding", "Yield — reduce speed and give right of way", "Merge and match traffic speed", "Slow to 30 km/h"],
                imageName: "sign_yield"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Railway crossing — yield and stop if a train is coming",
                explanation: "The crossbuck sign has the same meaning as a yield sign at a railway crossing. You must look and listen in both directions and stop if a train is approaching.",
                choices: ["Stop completely — train is crossing now", "Railway crossing — yield and stop if a train is coming", "Road closes ahead", "Slow to 30 km/h for rough track"],
                imageName: "sign_railway_crossing"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "This vehicle travels under 40 km/h — slow down",
                explanation: "The slow-moving vehicle emblem is mounted on the rear of vehicles that travel slower than 40 km/h such as farm equipment. Slow down and be prepared to pass safely when it is clear.",
                choices: ["Vehicle is turning right", "This vehicle travels under 40 km/h — slow down", "Vehicle is oversized", "Vehicle has a mechanical fault"],
                imageName: "sign_slow_moving_vehicle"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "School zone — reduce speed to 30 km/h",
                explanation: "The pentagon shape is used exclusively for school zone signs. Speed reduces to 30 km/h when children are present, on school days.",
                choices: ["Playground zone — 30 km/h sunrise to sunset", "Hospital zone ahead", "School zone — reduce speed to 30 km/h", "Pedestrian crossing zone"],
                imageName: "sign_school_zone"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Warning — hazard or unusual condition ahead",
                explanation: "Yellow diamond signs are warning signs. They alert you to dangerous or unusual conditions ahead such as curves, intersections, dips, or animals on the road.",
                choices: ["Mandatory rule — you must obey", "Warning — hazard or unusual condition ahead", "Service area nearby", "Construction zone speed limit"],
                imageName: "sign_curve_ahead"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Playground zone — 30 km/h from sunrise to sunset",
                explanation: "Playground zones are active from sunrise to sunset every day of the year, not just school hours. The speed limit drops to 30 km/h for the protection of children.",
                choices: ["School zone on school days only", "Playground zone — 30 km/h from sunrise to sunset", "Park entrance ahead", "Children crossing — stop always"],
                imageName: "sign_playground"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Road surface may be icy — reduce speed",
                explanation: "This sign warns that this section of road is prone to ice formation even when other roads are clear. It is especially common on bridges and shaded areas.",
                choices: ["Slippery road when wet only", "Road surface may be icy — reduce speed", "Winter tires required", "Road closed in winter"],
                imageName: "sign_icing"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Photo radar is in use — your speed may be recorded",
                explanation: "This sign warns that automated speed enforcement is active in this area. Tickets are mailed to the registered vehicle owner. Slow down.",
                choices: ["Police checkpoint ahead", "Photo radar is in use — your speed may be recorded", "Security cameras monitor this road", "Speed limit strictly enforced"],
                imageName: "sign_photo_speed_enforced"
            ),
            RoadRule(
                question: "What does this sign mean?",
                answer: "Stop sign ahead — begin slowing now",
                explanation: "This warning sign is used where the stop sign ahead may not be visible until you are too close to stop safely. Begin reducing your speed when you see this sign.",
                choices: ["You are approaching a yield sign", "Stop sign ahead — begin slowing now", "Traffic light ahead is red", "Road ends — turn required"],
                imageName: "sign_stop_ahead"
            ),
        ]
        return category
    }

    // MARK: Traffic Signals and Lights

    private static func makeTrafficSignals() -> Category {
        let category = Category(name: "Traffic Signals & Lights", icon: "light.beacon.max.fill", colorHex: "#16A085", order: 6)
        category.rules = [
            RoadRule(
                question: "What does a green traffic light allow you to do?",
                answer: "Turn left, right or drive straight through if the intersection is clear and safe",
                explanation: "A green light at an intersection means you may turn left, right or drive straight through the intersection, unless a sign prohibits any of these movements, once the intersection is clear and it is safe to do so.",
                choices: ["Proceed without checking for traffic", "Turn left, right or drive straight through if the intersection is clear and safe", "Only proceed straight ahead", "Turn right only"]
            ),
            RoadRule(
                question: "What should you do when approaching an amber (yellow) traffic light?",
                answer: "Stop before entering the crosswalk; proceed only if you cannot stop safely",
                explanation: "When approaching an amber (yellow) light at an intersection, you must stop before entering the crosswalk. If you have already entered, or cannot stop safely, proceed with caution.",
                choices: ["Speed up to clear the intersection", "Stop before entering the crosswalk; proceed only if you cannot stop safely", "Slow down and proceed if clear", "Treat it like a green light"]
            ),
            RoadRule(
                question: "Can you turn right on a red light in Saskatchewan?",
                answer: "Yes, after a full stop and yielding to pedestrians and cross-traffic, unless a sign prohibits it",
                explanation: "If you are making a right turn at an intersection where there is no sign prohibiting it, stop and yield the right of way to pedestrians and any other vehicles travelling through the intersection before you make the turn.",
                choices: ["No, you must always wait for green", "Yes, without stopping", "Yes, after a full stop and yielding to pedestrians and cross-traffic, unless a sign prohibits it", "Only between 7 pm and 7 am"]
            ),
            RoadRule(
                question: "What does a flashing green arrow for left turns indicate?",
                answer: "You may proceed in the direction of the arrow",
                explanation: "When approaching a red or green light and a flashing green (left turn) arrow, you may proceed in the direction of the green arrow, meaning oncoming traffic is stopped.",
                choices: ["Yield to oncoming traffic before turning left", "You may proceed in the direction of the arrow", "Wait for the arrow to become solid", "Proceed only if no pedestrians are present"]
            ),
            RoadRule(
                question: "What does a pedestrian flashing do-not-walk signal mean?",
                answer: "Finish crossing if already started; do not begin crossing",
                explanation: "A flashing do-not-walk means pedestrians should finish crossing the street if they have already started, but should not begin crossing if they have not yet stepped off the curb.",
                choices: ["Stop immediately wherever you are", "Finish crossing if already started; do not begin crossing", "Pedestrians must wait for the next cycle", "Vehicles must stop for all pedestrians"]
            ),
            RoadRule(
                question: "When can you make a U-turn at an intersection with traffic lights?",
                answer: "Only if a sign specifically permits it",
                explanation: "You may not make a U-turn at any intersection where there are traffic lights unless there is a sign to indicate U-turns are permitted.",
                choices: ["Any time the intersection is clear", "Only if a sign specifically permits it", "When the light is green and no traffic is coming", "Any time during off-peak hours"]
            ),
            RoadRule(
                question: "At a traffic light, when can you turn left from a one-way street onto another one-way street on a red light?",
                answer: "After stopping and yielding to pedestrians and vehicles, if no sign prohibits it",
                explanation: "The right-on-red rule also applies to making a left turn at the intersection of two one-way streets. Some intersections may have a sign prohibiting turns on red lights.",
                choices: ["Never -- left turns on red are always prohibited", "Only between midnight and 6 a.m.", "After stopping and yielding to pedestrians and vehicles, if no sign prohibits it", "Only if the street is one-way in both directions"]
            ),
            RoadRule(
                question: "What does alternating flashing amber (yellow) lights warn you of?",
                answer: "Traffic lights ahead are red or about to turn red",
                explanation: "Alternating flashing amber (yellow) lights may warn you that traffic lights ahead are red or about to turn red, giving you time to slow down and prepare to stop.",
                choices: ["Railway crossing ahead", "Traffic lights ahead are red or about to turn red", "School children are crossing", "Emergency vehicle approaching"]
            ),
        ]
        return category
    }

    // MARK: Distracted Driving

    private static func makeDistractedDriving() -> Category {
        let category = Category(name: "Distracted Driving", icon: "iphone.slash", colorHex: "#C0392B", order: 7)
        category.rules = [
            RoadRule(
                question: "Is holding, viewing or manipulating a hand-held cellphone while driving legal in Saskatchewan?",
                answer: "No -- it is prohibited",
                explanation: "Holding, viewing or manipulating a hand-held cellphone or mobile device is prohibited in Saskatchewan. This law applies to all drivers on all roads.",
                choices: ["Yes, briefly at red lights", "No -- it is prohibited", "Yes, if travelling below 50 km/h", "Only prohibited on highways"]
            ),
            RoadRule(
                question: "Can experienced drivers (not in the GDL program) use hands-free cellphones while driving?",
                answer: "Yes, if activated by voice commands or one-touch and properly mounted",
                explanation: "Experienced drivers, who are no longer in the GDL, can use hands-free cellphones if they are activated with voice commands or one-touch, and are dashboard, visor or cradle mounted.",
                choices: ["No, all cellphone use is banned while driving", "Yes, if activated by voice commands or one-touch and properly mounted", "Yes, if they use a wireless headset only", "Yes, any hands-free method is allowed"]
            ),
            RoadRule(
                question: "Are hands-free cellphones allowed for GDL (new) drivers?",
                answer: "No -- hands-free cellphones are prohibited for GDL drivers",
                explanation: "Hands-free cellphone or mobile devices are prohibited for drivers in the GDL program, including Learner, Novice 1 and Novice 2 drivers.",
                choices: ["Yes, with a Bluetooth headset", "No -- hands-free cellphones are prohibited for GDL drivers", "Yes, if mounted on the dashboard", "Only prohibited for Learner drivers"]
            ),
            RoadRule(
                question: "Approximately how many collisions per year in Saskatchewan are caused by distracted driving?",
                answer: "3,480 collisions per year (average 2019-2023)",
                explanation: "Over the past 5 years in Saskatchewan (2019-2023), on average there were 3,480 collisions every year due to distracted driving resulting in 754 injuries and 15 deaths.",
                choices: ["Around 500 per year", "Around 1,000 per year", "3,480 collisions per year (average 2019-2023)", "Over 10,000 per year"]
            ),
            RoadRule(
                question: "What happens if you receive a second conviction for using an electronic device while driving within 12 months?",
                answer: "The vehicle you are driving will be impounded for 7 days",
                explanation: "If you have a previous conviction within a 12-month period for using electronic communication devices while driving, and receive another ticket, it will result in the vehicle being impounded for seven days, regardless of who owns it.",
                choices: ["Your licence is suspended for 30 days", "The vehicle you are driving will be impounded for 7 days", "You pay double the fine", "Your licence is cancelled immediately"]
            ),
            RoadRule(
                question: "Which of the following counts as distracted driving?",
                answer: "Eating while driving",
                explanation: "Common driver distractions include persons, objects or events outside the vehicle, passengers, looking for something inside the vehicle, adjusting radio or controls, smoking and eating or drinking.",
                choices: ["Using cruise control", "Eating while driving", "Wearing sunglasses", "Using air conditioning"]
            ),
            RoadRule(
                question: "Can you use a cellphone to call 9-1-1 while driving in Saskatchewan?",
                answer: "Yes -- calling 9-1-1 is permitted for both new and experienced drivers",
                explanation: "Making 9-1-1 calls on cellphones while driving is allowed for both new and experienced drivers. All other hand-held cellphone use while driving is prohibited.",
                choices: ["No -- all cellphone use is banned while moving", "Yes -- calling 9-1-1 is permitted for both new and experienced drivers", "Only experienced drivers can call 9-1-1", "Only if pulled over to the side of the road"]
            ),
            RoadRule(
                question: "Which of the following is a legal hands-free option for experienced drivers?",
                answer: "A Bluetooth earpiece",
                explanation: "Hands-free use of cellphones while driving is allowed for experienced drivers, including devices that clip to the visor, headsets (wired or wireless), voice-activated devices, built-in systems, and Bluetooth earpieces.",
                choices: ["Holding the phone to your ear with one hand", "A Bluetooth earpiece", "Viewing the phone in your lap", "Texting at red lights"]
            ),
        ]
        return category
    }

    // MARK: Impaired Driving

    private static func makeImpairedDriving() -> Category {
        let category = Category(name: "Impaired Driving", icon: "exclamationmark.octagon.fill", colorHex: "#922B21", order: 8)
        category.rules = [
            RoadRule(
                question: "At what BAC level does impaired driving become a Criminal Code offence in Canada?",
                answer: ".08 (80 mg per 100 ml of blood)",
                explanation: "It is a criminal offence to drive when you have over 80 mg or more of alcohol per 100 ml of blood (or .08%). If your blood alcohol content (BAC) is over .08 you have committed a Criminal Code offence.",
                choices: [".04 BAC", ".06 BAC", ".08 (80 mg per 100 ml of blood)", ".10 BAC"]
            ),
            RoadRule(
                question: "At what BAC level does an experienced driver face a roadside administrative licence suspension in Saskatchewan?",
                answer: "Exceeding .04 to .08 BAC",
                explanation: "Experienced drivers who register a BAC level exceeding .04 to .08 will lose their licence at roadside and face consequences such as vehicle impoundment and mandatory ignition interlock.",
                choices: ["Any detectable alcohol", "Exceeding .04 to .08 BAC", "Exceeding .08 BAC only", "Exceeding .10 BAC"]
            ),
            RoadRule(
                question: "What is the BAC limit for new drivers (including GDL and drivers 21 and under) in Saskatchewan?",
                answer: "Zero -- any detectable alcohol results in suspension",
                explanation: "New drivers caught with any detectable amount of alcohol or drugs will be suspended at roadside. There is zero tolerance for alcohol for new drivers.",
                choices: [".04 BAC like experienced drivers", ".02 BAC", "Zero -- any detectable alcohol results in suspension", ".05 BAC"]
            ),
            RoadRule(
                question: "Who is classified as a new driver under Saskatchewan impaired driving rules?",
                answer: "Drivers 21 and under, all GDL drivers, and those with no licence in the last five years",
                explanation: "New drivers include those 21 years of age and under, Learner (Class 7), Class 5 Novice 1 and Novice 2, and drivers with no licence in the last five years, among others.",
                choices: ["Only drivers under 18", "Only Learner licence holders", "Drivers 21 and under, all GDL drivers, and those with no licence in the last five years", "Drivers under 25 only"]
            ),
            RoadRule(
                question: "At a BAC of .05 to .09, how many times more likely is a crash compared to a sober driver?",
                answer: "11 times more likely",
                explanation: "The handbook states that at .05 to .09 BAC, a driver is 11 times more likely to be involved in a crash. The risk increases dramatically as BAC rises.",
                choices: ["2 times more likely", "5 times more likely", "11 times more likely", "48 times more likely"]
            ),
            RoadRule(
                question: "Is drug-impaired driving treated as seriously as alcohol-impaired driving in Saskatchewan?",
                answer: "Yes -- it carries the same penalties",
                explanation: "Drug-impaired driving is considered as serious an offence as alcohol-impaired driving, and carries the same penalties. There is zero tolerance for drugs for both new and experienced drivers.",
                choices: ["No -- drug impairment carries lighter penalties", "Yes -- it carries the same penalties", "Only if a blood test proves impairment", "No -- only alcohol is tested at roadside"]
            ),
            RoadRule(
                question: "How long is a first-offence roadside licence suspension for a new driver caught with any alcohol or drugs?",
                answer: "60 days",
                explanation: "For a first offence, a new driver caught with any detectable amount of alcohol or drugs will receive a 60-day roadside licence suspension, plus a 3-day vehicle impoundment.",
                choices: ["7 days", "30 days", "60 days", "90 days"]
            ),
            RoadRule(
                question: "What is the only way to eliminate alcohol from the body?",
                answer: "Time",
                explanation: "Only time can eliminate alcohol from the body. You cannot successfully sleep off a night of heavy drinking in a few hours. Coffee, water, and food do not speed up the process.",
                choices: ["Drinking coffee", "Eating food", "Time", "Cold water and exercise"]
            ),
            RoadRule(
                question: "What synergistic effect occurs when combining alcohol and drugs?",
                answer: "Impairment is multiplied, not just added together",
                explanation: "When combining drugs and alcohol, the impairing effect on the brain is far greater than the combined individual effects -- it is a multiplier effect, not simply the sum of the two.",
                choices: ["The effects cancel each other out", "Impairment is multiplied, not just added together", "Only the drug causes impairment", "The body processes both faster"]
            ),
        ]
        return category
    }

    // MARK: Sharing the Road

    private static func makeSharingTheRoad() -> Category {
        let category = Category(name: "Sharing the Road", icon: "car.2.fill", colorHex: "#1A5276", order: 9)
        category.rules = [
            RoadRule(
                question: "When a school bus has its red flashing lights activated and stop arm out, what must you do?",
                answer: "Stop no closer than 5 m from the bus and wait until red lights are off and the stop arm is retracted",
                explanation: "When approaching a bus with its stop arm out and red flashing lights activated, you must stop no closer than 5 m (15 ft.) from the front or back of the bus and must not advance until the driver turns off the flashing red lights and deactivates the stop arm.",
                choices: ["Slow to 30 km/h and pass carefully", "Stop only if children are visible", "Stop no closer than 5 m from the bus and wait until red lights are off and the stop arm is retracted", "Stop on the same side of the road only"]
            ),
            RoadRule(
                question: "If a school bus has amber flashing lights, what should you do?",
                answer: "Slow down and proceed with caution",
                explanation: "When approaching a school bus with amber flashing lights, slow down and proceed with caution. Amber lights warn that the red lights are about to activate and the bus is preparing to stop.",
                choices: ["Stop immediately", "Slow down and proceed with caution", "Maintain speed and pass quickly", "Stop only if children are visible"]
            ),
            RoadRule(
                question: "Do you need to stop for a school bus with red flashing lights if you are on the opposite side of a divided highway?",
                answer: "No -- you do not need to stop on the opposite side of a divided highway",
                explanation: "Passing a school bus with red flashing lights is a serious offence, but you do not have to stop if you are travelling in the opposite direction on a divided highway.",
                choices: ["Yes, always stop on both sides", "No -- you do not need to stop on the opposite side of a divided highway", "Only stop if the speed limit is under 80 km/h", "Stop only in urban areas"]
            ),
            RoadRule(
                question: "What must you do when approached by an emergency vehicle with flashing lights or a siren?",
                answer: "Drive as close as possible to the right edge of the road and stop at intersections",
                explanation: "When approached by an emergency vehicle with its lights flashing or sirens engaged, you must immediately drive as closely as possible to the right edge of the roadway and not enter the next intersection until the emergency vehicle has passed.",
                choices: ["Maintain speed and move one lane to the right", "Stop wherever you are immediately", "Drive as close as possible to the right edge of the road and stop at intersections", "Speed up to clear the path"]
            ),
            RoadRule(
                question: "What is the large truck no-zone?",
                answer: "The blind spot areas around a large truck where crashes are most likely",
                explanation: "All drivers should avoid a large truck's no-zone. The no-zone refers to the blindspot areas around big trucks, where crashes are most likely to occur. Large trucks have bigger blindspots than cars on both sides and in the front and rear.",
                choices: ["The area directly in front of a truck", "The blind spot areas around a large truck where crashes are most likely", "The 50 m zone behind a truck", "The space required for a truck to brake"]
            ),
            RoadRule(
                question: "Is it legal to move into the same lane alongside a motorcycle, even if the lane is wide?",
                answer: "No -- it is illegal and extremely hazardous",
                explanation: "Never move into the same lane beside a motorcycle, even if the lane is wide and the motorcyclist is riding to one side. It is not only illegal, it is extremely hazardous.",
                choices: ["Yes, if the lane is wide enough", "Yes, if you signal first", "No -- it is illegal and extremely hazardous", "Only if travelling at the same speed"]
            ),
            RoadRule(
                question: "How should you pass a cyclist on the road?",
                answer: "Pass like any other vehicle, giving ample room and not passing too closely",
                explanation: "Pass a cyclist like you would any other vehicle. Give them room. Do not pass too closely. When overtaking a motorcycle or bicycle in your lane, you must pass in the same manner as you would pass a car.",
                choices: ["Stay in your lane -- cyclists must move over", "Pass like any other vehicle, giving ample room and not passing too closely", "Use your horn to warn them first", "Only pass if travelling more than 20 km/h faster"]
            ),
            RoadRule(
                question: "When meeting large trucks or farm equipment on a rural road, what should you do?",
                answer: "Slow down and pull as far to the right as possible; you may have to stop",
                explanation: "When meeting large trucks or farm equipment, slow down and pull as far to the right as possible. You may have to stop. Farm equipment such as combines and tractors may travel only 10 to 40 km/h.",
                choices: ["Maintain speed and pass quickly", "Move to the left lane", "Slow down and pull as far to the right as possible; you may have to stop", "Flash your lights as a warning"]
            ),
            RoadRule(
                question: "What is the minimum fine for passing a school bus with red flashing lights?",
                answer: "$360",
                explanation: "Passing a school bus with red flashing lights is a serious offence and will result in a minimum fine of $360.",
                choices: ["$120", "$200", "$360", "$500"]
            ),
        ]
        return category
    }

    // MARK: Winter Driving

    private static func makeWinterDriving() -> Category {
        let category = Category(name: "Winter Driving", icon: "snowflake", colorHex: "#2471A3", order: 10)
        category.rules = [
            RoadRule(
                question: "What is the main cause of collisions in winter months in Saskatchewan?",
                answer: "Failing to adjust to changing conditions",
                explanation: "The main cause of collisions in winter months is failing to adjust to changing conditions. Snow, ice and freezing rain reduce traction, while blowing snow and fog may severely limit visibility.",
                choices: ["Mechanical failures", "Failing to adjust to changing conditions", "Speeding above posted limits", "Driving without headlights"]
            ),
            RoadRule(
                question: "What is black ice and why is it dangerous?",
                answer: "A thin transparent layer of ice on pavement that is nearly invisible",
                explanation: "Black ice is a thin layer of transparent ice found on the road or other paved surfaces. It is especially dangerous because it looks like wet pavement. You should not use cruise control on roads where black ice may be present.",
                choices: ["Dark-coloured asphalt that is slippery in rain", "A thin transparent layer of ice on pavement that is nearly invisible", "Ice that forms in shaded areas only", "Compacted snow that appears dark"]
            ),
            RoadRule(
                question: "What following distance is recommended during the first snowfalls of winter?",
                answer: "Five seconds",
                explanation: "During the first few snowfalls, drive very slowly and keep a five-second following distance. It takes time to change from your summer driving patterns.",
                choices: ["Two seconds", "Three seconds", "Five seconds", "Ten seconds"]
            ),
            RoadRule(
                question: "Should you use cruise control on icy or slippery roads?",
                answer: "No -- never use cruise control on icy or slippery roads",
                explanation: "You should not use cruise control on icy or slippery roads. This is even more important when the road may have black ice formed on it. Cruise control can cause wheels to spin and loss of control.",
                choices: ["Yes, it helps maintain steady speed", "No -- never use cruise control on icy or slippery roads", "Only at speeds below 60 km/h", "Only on highways, not city streets"]
            ),
            RoadRule(
                question: "What driving technique is essential on slippery winter roads?",
                answer: "Gentle acceleration, gentle braking and small smooth steering movements",
                explanation: "Winter driving calls for special driving skills. This means gentle acceleration, gentle braking and small, smooth steering movements. Reduced traction means the grip between your tires and the slippery surface is fragile.",
                choices: ["Quick, decisive steering movements", "Gentle acceleration, gentle braking and small smooth steering movements", "Pumping the brakes repeatedly", "Accelerating hard to maintain momentum"]
            ),
            RoadRule(
                question: "If you are stranded in your vehicle during a blizzard, what is the most important thing to do?",
                answer: "Stay with your vehicle",
                explanation: "Always stay with your vehicle if stranded. Many people die when they leave their vehicles to walk for help in a blizzard. If you stay with your vehicle, you have a better chance of surviving and are more likely to be found.",
                choices: ["Walk to the nearest town for help", "Stay with your vehicle", "Flag down passing vehicles from the road", "Call for help and then start walking"]
            ),
            RoadRule(
                question: "What happens to stopping distance on slippery surfaces compared to dry roads?",
                answer: "It increases significantly, requiring much more distance to stop",
                explanation: "Because there is reduced traction available for stopping and turning, reduce your speed when conditions are wet or slippery. Give yourself a following distance even longer than three seconds.",
                choices: ["It stays about the same with ABS brakes", "It increases significantly, requiring much more distance to stop", "It decreases because tires grip differently", "It only increases slightly"]
            ),
            RoadRule(
                question: "In fog, blowing snow or heavy rain, should you use high beams or low beams?",
                answer: "Low beams",
                explanation: "In fog, blowing snow or heavy rain you will see better if you drive with your lights on low beam. High beams reflect off precipitation and reduce visibility.",
                choices: ["High beams for maximum visibility", "Low beams", "No headlights -- they create glare", "Parking lights only"]
            ),
        ]
        return category
    }

    // MARK: GDL Program

    private static func makeGDLProgram() -> Category {
        let category = Category(name: "GDL Program", icon: "graduationcap.fill", colorHex: "#1E8449", order: 11)
        category.rules = [
            RoadRule(
                question: "How many stages are there in Saskatchewan's Graduated Driver Licensing (GDL) program?",
                answer: "Three -- Learner, Novice 1 and Novice 2",
                explanation: "There are three stages to Saskatchewan's GDL program -- Learner, Novice 1 and Novice 2. As drivers pass through these stages, they see fewer restrictions at each stage until they graduate to an experienced Class 5 licence.",
                choices: ["Two stages", "Three -- Learner, Novice 1 and Novice 2", "Four stages", "Five stages"]
            ),
            RoadRule(
                question: "How long must a Learner (Class 7) driver hold their licence before taking their Class 5 road test?",
                answer: "Nine months",
                explanation: "A driver with a Class 7 licence must retain that classification for at least nine months before becoming eligible for any examinations toward obtaining a licence in any other class.",
                choices: ["Three months", "Six months", "Nine months", "Twelve months"]
            ),
            RoadRule(
                question: "How long must a Novice 1 driver hold their licence before advancing to Novice 2?",
                answer: "Six months",
                explanation: "A Class 5 Novice 1 driver must practise driving for six months before advancing to Novice 2 status. This six-month period excludes interruptions such as suspensions or non-renewals.",
                choices: ["Three months", "Six months", "Nine months", "Twelve months"]
            ),
            RoadRule(
                question: "How long must a Novice 2 driver be incident-free before graduating to a full Class 5 licence?",
                answer: "12 months free of at-fault collisions, traffic convictions and suspensions",
                explanation: "Novice 2 drivers must drive for 12 months free of at-fault collisions, traffic convictions and licence suspensions. Any incident restarts the 12-month period from the date of that incident.",
                choices: ["6 months", "9 months", "12 months free of at-fault collisions, traffic convictions and suspensions", "18 months"]
            ),
            RoadRule(
                question: "How many passengers can a Novice 1 driver carry (outside immediate family) between midnight and 5 a.m.?",
                answer: "None -- only immediate family members are allowed as passengers during those hours",
                explanation: "Between the hours of midnight and 5 a.m., passengers (excluding the supervising driver) must be immediate family members for Novice 1 drivers.",
                choices: ["One passenger only", "Two passengers", "None -- only immediate family members are allowed as passengers during those hours", "No restriction between midnight and 5 a.m."]
            ),
            RoadRule(
                question: "Can a Learner (Class 7) driver use any type of cellphone while driving?",
                answer: "No -- all cellphone use is prohibited for Learner drivers",
                explanation: "Learner and Novice drivers cannot use any type of cellphone -- hand-held or hands-free -- while driving. This is stricter than the rules for experienced drivers.",
                choices: ["Yes, hands-free only", "Yes, voice commands only", "No -- all cellphone use is prohibited for Learner drivers", "Only to call 9-1-1"]
            ),
            RoadRule(
                question: "What is the minimum age to apply for a Learner (Class 7) licence in Saskatchewan?",
                answer: "16 years (15 with High School Driver Education enrollment)",
                explanation: "The minimum age for a Class 7 licence is 16 years, or 15 years if enrolled in a certified High School Driver Education Program. Persons under 18 require parental consent.",
                choices: ["14 years", "15 years in all cases", "16 years (15 with High School Driver Education enrollment)", "17 years"]
            ),
            RoadRule(
                question: "What are the BAC requirements for all GDL drivers?",
                answer: "Zero BAC -- no alcohol or drugs at any level",
                explanation: "GDL drivers (Learner, Novice 1 and Novice 2) cannot consume any amount of alcohol or drugs and drive -- zero BAC is required. This applies regardless of age.",
                choices: ["The same as experienced drivers (.04)", "Half of the experienced driver limit (.02)", "Zero BAC -- no alcohol or drugs at any level", "No restriction if over 19"]
            ),
        ]
        return category
    }

    // MARK: Passing and Lane Changes

    private static func makePassingAndLaneChanges() -> Category {
        let category = Category(name: "Passing & Lane Changes", icon: "arrow.left.and.right.square.fill", colorHex: "#7D3C98", order: 12)
        category.rules = [
            RoadRule(
                question: "When are you prohibited from passing another vehicle?",
                answer: "On solid or double solid yellow lines, crests of hills, curves, and intersections with limited sight distance",
                explanation: "Do not cross solid or double solid yellow lines. Do not pass on the crest of a hill, before a curve, at intersections or any place where your sight distance is limited. Head-on collisions are usually fatal.",
                choices: ["Only when there is no oncoming traffic", "On solid or double solid yellow lines, crests of hills, curves, and intersections with limited sight distance", "Only in heavy rain", "Only in school zones and playground zones"]
            ),
            RoadRule(
                question: "What is the minimum following distance you should maintain before initiating a pass?",
                answer: "Three seconds",
                explanation: "Maintain a minimum three-second following distance between you and the vehicle you are following. When you decide to pass, accelerate to build up speed before passing.",
                choices: ["One second", "Two seconds", "Three seconds", "Five seconds"]
            ),
            RoadRule(
                question: "On which side must you normally pass other vehicles?",
                answer: "On the left",
                explanation: "When passing other vehicles, you must always pass on the left except where there are two or more traffic lanes in your direction, or when the vehicle ahead is turning left and you can pass safely on the right without driving on the shoulder.",
                choices: ["On the right", "On the left", "On either side", "On the shoulder"]
            ),
            RoadRule(
                question: "What do yellow directional dividing lines on the road separate?",
                answer: "Traffic travelling in opposite directions",
                explanation: "Yellow directional dividing lines separate traffic travelling in opposite directions. White line markings are used to separate traffic travelling in the same direction.",
                choices: ["Traffic travelling in the same direction", "Traffic travelling in opposite directions", "Driving lanes from bike lanes", "Highway lanes from exit ramps"]
            ),
            RoadRule(
                question: "How far in advance should you signal before turning at highway speeds (above 60 km/h)?",
                answer: "At least 150 m",
                explanation: "At higher speeds, signal at least 150 m from the corner. At speeds under 60 km/h, signal at least 30 m before turning.",
                choices: ["30 m", "50 m", "100 m", "At least 150 m"]
            ),
            RoadRule(
                question: "What steps must you complete before changing lanes?",
                answer: "Signal, check mirrors, and shoulder check the blind spot",
                explanation: "When changing lanes, you must signal and do mirror and shoulder checks before you begin to move out of your lane. You must check that the lane is clear and no one else is moving into it.",
                choices: ["Only check the mirror before moving", "Signal first, then move over", "Signal, check mirrors, and shoulder check the blind spot", "Only a shoulder check is required"]
            ),
            RoadRule(
                question: "Can you cross a solid white line separating lanes?",
                answer: "No -- where a solid line separates lanes, you may not cross it",
                explanation: "Where a solid line separates lanes, you may not move across the solid line. The only exceptions are double lines in the centre of a highway where the line nearest you is a broken line, or centre turning lanes.",
                choices: ["Yes, if it is safe to do so", "No -- where a solid line separates lanes, you may not cross it", "Yes, but only for passing", "Only in an emergency"]
            ),
            RoadRule(
                question: "What is a zipper merge?",
                answer: "Using both lanes in a construction zone until the lane ends, then alternating into the open lane",
                explanation: "A zipper merge means drivers use both lanes of traffic until the lane ends, and then alternate in zipper fashion into the open lane. It makes traffic flow more quickly and efficiently.",
                choices: ["Merging early into the continuing lane as soon as possible", "Using both lanes in a construction zone until the lane ends, then alternating into the open lane", "Merging only when directed by a flag person", "Moving to the left lane before the merge point"]
            ),
        ]
        return category
    }

    // MARK: Seatbelts and Safety

    private static func makeSeatbeltsAndSafety() -> Category {
        let category = Category(name: "Seatbelts & Safety", icon: "bolt.shield.fill", colorHex: "#117A65", order: 13)
        category.rules = [
            RoadRule(
                question: "In Saskatchewan, who is required to wear a seatbelt?",
                answer: "Every vehicle occupant where seatbelts are provided",
                explanation: "In Saskatchewan, every vehicle occupant must wear a seatbelt where they are provided in a properly adjusted and securely fastened manner. This is the law and it significantly increases your chances of surviving a collision.",
                choices: ["Only the driver", "Driver and front passenger only", "Every vehicle occupant where seatbelts are provided", "Only passengers under 16"]
            ),
            RoadRule(
                question: "Who is legally responsible for ensuring passengers under 16 wear seatbelts?",
                answer: "The driver",
                explanation: "Drivers are legally responsible to ensure that passengers under 16 years of age use seatbelts where available and child safety seats when appropriate. Passengers aged 16 and older are responsible for buckling themselves up.",
                choices: ["The parent or guardian only", "The driver", "The passenger themselves", "No one -- it is optional for under 16"]
            ),
            RoadRule(
                question: "In Saskatchewan, children under what age must use an approved car seat or booster seat?",
                answer: "Under 7 years old",
                explanation: "In Saskatchewan, children under seven years old must be properly fitted into correctly installed and approved car seats or booster seats for their size, weight, height and age.",
                choices: ["Under 4 years old", "Under 5 years old", "Under 7 years old", "Under 10 years old"]
            ),
            RoadRule(
                question: "Wearing a seatbelt can decrease your chances of being killed or seriously injured in a collision by approximately how much?",
                answer: "50 percent",
                explanation: "Wearing a seatbelt can decrease your chances of being killed or seriously injured in a collision by as much as 50%. A passenger without a seatbelt can become a dangerous flying object during a collision.",
                choices: ["10 percent", "25 percent", "50 percent", "75 percent"]
            ),
            RoadRule(
                question: "Where should the lap portion of a seatbelt be positioned?",
                answer: "Over the pelvis, low and snug",
                explanation: "Put the lap belt on, adjusting it to fit over your pelvis, and pull it snug. The lap belt is designed to take the force on your pelvis, not your stomach. Keep the lap portion low.",
                choices: ["Across the stomach", "Over the pelvis, low and snug", "Across the chest", "Across the hip bones and stomach"]
            ),
            RoadRule(
                question: "Should children be placed in the front seat of a car with a passenger-side airbag?",
                answer: "No -- children should never be placed in front of a passenger-side airbag",
                explanation: "Children should never be put in the front seat of cars equipped with passenger-side airbags. The force of an airbag deploying is enough to critically injure or kill an infant or small child.",
                choices: ["Yes, with a proper car seat", "No -- children should never be placed in front of a passenger-side airbag", "Yes, if the child weighs more than 36 kg", "Only children under 2 should avoid the front seat"]
            ),
            RoadRule(
                question: "Can car seats or booster seats be skipped when a child is in a taxi or rideshare vehicle?",
                answer: "No -- car seats must be used no matter who is transporting the child",
                explanation: "Car seats or booster seats must be used no matter who is transporting the child, including grandparents, caregivers and if they are in a taxi or rideshare vehicle.",
                choices: ["Yes, taxis are exempt", "No -- car seats must be used no matter who is transporting the child", "Only if the trip is longer than 30 minutes", "Only for children under 2"]
            ),
            RoadRule(
                question: "Are airbags a replacement for seatbelts?",
                answer: "No -- seatbelts alone provide all the protection needed in low and moderate-speed impacts",
                explanation: "Airbags are not a replacement for seatbelts. Seatbelts alone provide all the protection a person needs in low and moderate-speed impacts. Airbags are most effective in high-speed crashes.",
                choices: ["Yes, modern airbags make seatbelts optional", "No -- seatbelts alone provide all the protection needed in low and moderate-speed impacts", "Only for rear-seat passengers", "Only for children under 12"]
            ),
        ]
        return category
    }
}

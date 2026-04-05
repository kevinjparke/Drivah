//
//  RoadSign.swift
//  Drivah
//

import SwiftUI

struct RoadSign: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let category: SignCategory
    let imageName: String  // Must match an image set name in Assets.xcassets
    let tip: String
}

// MARK: - Category

enum SignCategory: String, CaseIterable, Identifiable {
    case regulatory  = "Regulatory"
    case warning     = "Warning"
    case information = "Information"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .regulatory:  return "exclamationmark.octagon.fill"
        case .warning:     return "exclamationmark.triangle.fill"
        case .information: return "info.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .regulatory:  return .red
        case .warning:     return Color(red: 0.9, green: 0.7, blue: 0)
        case .information: return .blue
        }
    }

    var description: String {
        switch self {
        case .regulatory:  return "Tell you what you must or must not do"
        case .warning:     return "Alert you to hazards ahead"
        case .information: return "Provide guidance and directions"
        }
    }
}

// MARK: - Sign Library

extension RoadSign {

    static let all: [RoadSign] = regulatory + warning + information

    static func byCategory(_ category: SignCategory) -> [RoadSign] {
        all.filter { $0.category == category }
    }

    // MARK: Regulatory

    static let regulatory: [RoadSign] = [
        RoadSign(
            name: "Stop",
            description: "Come to a complete stop before the stop line, crosswalk, or intersection. Proceed only when safe.",
            category: .regulatory,
            imageName: "sign_stop",
            tip: "A rolling stop is an automatic fail on the SGI road test. Wheels must fully stop."
        ),
        RoadSign(
            name: "Yield",
            description: "Slow down and give way to traffic in the intersection or roadway. Stop if necessary.",
            category: .regulatory,
            imageName: "sign_yield",
            tip: "Unlike a stop sign, you don't always have to stop — but you must give way."
        ),
        RoadSign(
            name: "Speed Limit 50",
            description: "Maximum speed allowed is 50 km/h. This is the default urban speed limit in Saskatchewan.",
            category: .regulatory,
            imageName: "sign_speed_50",
            tip: "Speed limits apply in ideal conditions. You can be charged for driving too fast even under the limit in poor weather."
        ),
        RoadSign(
            name: "Speed Limit 100",
            description: "Maximum speed is 100 km/h. Common on Saskatchewan rural highways.",
            category: .regulatory,
            imageName: "sign_speed_100",
            tip: "Some Saskatchewan highways are posted at 110 km/h — always obey the posted sign."
        ),
        RoadSign(
            name: "No Entry",
            description: "You must not enter this road. Often found at exit ramps and one-way streets.",
            category: .regulatory,
            imageName: "sign_no_entry",
            tip: "If you see this on a highway, you are about to drive into oncoming traffic."
        ),
        RoadSign(
            name: "No Left Turn",
            description: "Left turns are prohibited at this intersection.",
            category: .regulatory,
            imageName: "sign_no_left_turn",
            tip: "Look for time-restricted versions — some only prohibit left turns during peak hours."
        ),
        RoadSign(
            name: "No Right Turn",
            description: "Right turns are prohibited at this intersection.",
            category: .regulatory,
            imageName: "sign_no_right_turn",
            tip: "Common near school zones and pedestrian-heavy intersections."
        ),
        RoadSign(
            name: "No U-Turn",
            description: "U-turns are prohibited here.",
            category: .regulatory,
            imageName: "sign_no_u_turn",
            tip: "Even if not posted, U-turns are illegal wherever they create a hazard."
        ),
        RoadSign(
            name: "One Way",
            description: "Traffic flows in one direction only — the direction of the arrow.",
            category: .regulatory,
            imageName: "sign_one_way",
            tip: "If you're on a one-way street and turned the wrong way, you'll see No Entry signs."
        ),
        RoadSign(
            name: "No Passing Zone",
            description: "Passing other vehicles is not permitted in this zone.",
            category: .regulatory,
            imageName: "sign_no_passing",
            tip: "A pennant-shaped (triangular) version is also posted on the left side of the road."
        ),
        RoadSign(
            name: "Keep Right",
            description: "Stay to the right of a median, island, or obstruction ahead.",
            category: .regulatory,
            imageName: "sign_keep_right",
            tip: "Often placed at the start of medians or highway splits."
        ),
        RoadSign(
            name: "Do Not Pass",
            description: "Overtaking is prohibited. Stay behind the vehicle ahead.",
            category: .regulatory,
            imageName: "sign_do_not_pass",
            tip: "Often paired with a solid yellow centre line on the road."
        ),
    ]

    // MARK: Warning

    static let warning: [RoadSign] = [
        RoadSign(
            name: "Curve Ahead",
            description: "The road curves ahead. Slow down and stay in your lane.",
            category: .warning,
            imageName: "sign_curve_ahead",
            tip: "Your speed through a curve should be low enough that you feel no sideways pull."
        ),
        RoadSign(
            name: "Winding Road",
            description: "A series of curves ahead. Reduce speed and be prepared for multiple turns.",
            category: .warning,
            imageName: "sign_winding_road",
            tip: "Common on rural Saskatchewan roads. The curves may extend for several kilometres."
        ),
        RoadSign(
            name: "Steep Hill Ahead",
            description: "A steep downgrade is ahead. Use a lower gear to control your speed.",
            category: .warning,
            imageName: "sign_steep_hill",
            tip: "Riding your brakes downhill overheats them. Downshift and use engine braking instead."
        ),
        RoadSign(
            name: "Slippery Road",
            description: "Road surface may be slippery, especially when wet. Reduce speed.",
            category: .warning,
            imageName: "sign_slippery_road",
            tip: "Saskatchewan roads can be icy from October through April. Common near bridges."
        ),
        RoadSign(
            name: "Pedestrian Crossing",
            description: "A crosswalk is ahead. Watch for people crossing the road.",
            category: .warning,
            imageName: "sign_pedestrian_crossing",
            tip: "You must stop and yield to pedestrians in or entering a marked crosswalk."
        ),
        RoadSign(
            name: "School Zone",
            description: "A school is nearby. Speed limit drops to 30 km/h when children are present.",
            category: .warning,
            imageName: "sign_school_zone",
            tip: "The pentagon shape is unique to school zone signs — you'll only ever see it there."
        ),
        RoadSign(
            name: "Railway Crossing",
            description: "A railway track crosses the road ahead. Watch and listen for trains.",
            category: .warning,
            imageName: "sign_railway_crossing",
            tip: "Never race a train. A train at 100 km/h takes over a kilometre to stop."
        ),
        RoadSign(
            name: "Intersection Ahead",
            description: "An intersection is approaching. Be prepared to yield or stop.",
            category: .warning,
            imageName: "sign_intersection",
            tip: "The specific intersection shape (T, Y, offset) may be shown on the sign."
        ),
        RoadSign(
            name: "T-Intersection",
            description: "The road ends ahead. You must turn left or right.",
            category: .warning,
            imageName: "sign_t_intersection",
            tip: "The road you are on does not continue — plan your turn in advance."
        ),
        RoadSign(
            name: "Merging Traffic",
            description: "Another lane of traffic is merging into your lane ahead.",
            category: .warning,
            imageName: "sign_merging_traffic",
            tip: "The merging driver must yield, but you should make space if it is safe to do so."
        ),
        RoadSign(
            name: "Two-Way Traffic",
            description: "You are leaving a divided road and entering a two-way section.",
            category: .warning,
            imageName: "sign_two_way_traffic",
            tip: "Stay right of the centre line and watch for oncoming traffic."
        ),
        RoadSign(
            name: "Divided Highway Begins",
            description: "A divided highway with a median starts ahead. Keep right.",
            category: .warning,
            imageName: "sign_divided_highway_begins",
            tip: "Traffic flows in opposite directions separated by a median or barrier."
        ),
        RoadSign(
            name: "Divided Highway Ends",
            description: "The divided highway ends. Prepare for two-way traffic.",
            category: .warning,
            imageName: "sign_divided_highway_ends",
            tip: "Oncoming traffic will share the road after this point — stay alert."
        ),
        RoadSign(
            name: "Animal Crossing",
            description: "Wild animals frequently cross this road. Watch for deer especially at dawn and dusk.",
            category: .warning,
            imageName: "sign_animal_crossing",
            tip: "If you see one deer, there are often more. Slow down and scan the roadside."
        ),
        RoadSign(
            name: "Bump",
            description: "A raised bump or rough surface is ahead. Slow down to avoid damage.",
            category: .warning,
            imageName: "sign_bump",
            tip: "Hitting a bump at speed can damage your suspension and cause loss of control."
        ),
        RoadSign(
            name: "Dip",
            description: "A dip or low point in the road is ahead. Slow down.",
            category: .warning,
            imageName: "sign_dip",
            tip: "Dips can conceal standing water after rain. Approach carefully."
        ),
        RoadSign(
            name: "Traffic Signal Ahead",
            description: "A traffic light is ahead. Be prepared to stop.",
            category: .warning,
            imageName: "sign_traffic_signal",
            tip: "Common where signals are unexpected, such as on rural roads entering towns."
        ),
    ]

    // MARK: Information

    static let information: [RoadSign] = [
        RoadSign(
            name: "Hospital",
            description: "A hospital is in this direction. Follow the H signs in an emergency.",
            category: .information,
            imageName: "sign_hospital",
            tip: "Blue signs with white symbols are service information — not regulatory."
        ),
        RoadSign(
            name: "Gas Station",
            description: "Fuel is available ahead or in the indicated direction.",
            category: .information,
            imageName: "sign_gas_station",
            tip: "On Saskatchewan highways, gas stations can be 100+ km apart. Don't let your tank run low."
        ),
        RoadSign(
            name: "Rest Area",
            description: "A rest stop with facilities is ahead.",
            category: .information,
            imageName: "sign_rest_area",
            tip: "Fatigue is a leading cause of highway accidents. Stop and rest if you feel drowsy."
        ),
        RoadSign(
            name: "Food & Dining",
            description: "Food services are available ahead or nearby.",
            category: .information,
            imageName: "sign_food",
            tip: "On rural highways these signs are common at upcoming town exits."
        ),
        RoadSign(
            name: "Highway Marker",
            description: "Identifies the route number of the highway you are travelling on.",
            category: .information,
            imageName: "sign_highway_marker",
            tip: "Trans-Canada routes use a maple leaf shield. Provincial routes use rectangular green signs."
        ),
        RoadSign(
            name: "Camping",
            description: "A campground or camping facility is nearby.",
            category: .information,
            imageName: "sign_camping",
            tip: "Saskatchewan has many provincial parks — these signs are common in summer."
        ),
    ]
}

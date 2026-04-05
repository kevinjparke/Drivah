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
        RoadSign(
            name: "Work Zone Speed",
            description: "Slow down to the posted speed when entering a construction or work zone.",
            category: .regulatory,
            imageName: "sign_work_zone_speed",
            tip: "Fines are doubled in work zones. Slow down even if workers aren't visibly present."
        ),
        RoadSign(
            name: "Passing Permitted",
            description: "You may pass other vehicles when it is safe to do so.",
            category: .regulatory,
            imageName: "sign_passing_permitted",
            tip: "Always check oncoming traffic and signal before passing — the sign permits it but doesn't make it safe."
        ),
        RoadSign(
            name: "U-Turn Permitted",
            description: "U-turns are allowed at this location.",
            category: .regulatory,
            imageName: "sign_u_turn_permitted",
            tip: "Even where permitted, only make a U-turn when it is safe and you have a clear view in both directions."
        ),
        RoadSign(
            name: "Heavy Trucks — Use This Road",
            description: "Heavy trucks must use this designated route.",
            category: .regulatory,
            imageName: "sign_heavy_trucks",
            tip: "Used to direct commercial traffic away from residential streets or weight-restricted roads."
        ),
        RoadSign(
            name: "No Heavy Trucks",
            description: "Heavy trucks are prohibited on this road.",
            category: .regulatory,
            imageName: "sign_no_heavy_trucks",
            tip: "Common on roads with weight or clearance restrictions such as older bridges."
        ),
        RoadSign(
            name: "Dangerous Goods Route",
            description: "Vehicles carrying dangerous goods must use this route.",
            category: .regulatory,
            imageName: "sign_dangerous_goods",
            tip: "These routes are designated to keep hazardous materials away from populated areas."
        ),
        RoadSign(
            name: "No Dangerous Goods",
            description: "Vehicles carrying dangerous goods are prohibited from this road.",
            category: .regulatory,
            imageName: "sign_no_dangerous_goods",
            tip: "Common near tunnels, bridges, and densely populated urban areas."
        ),
        RoadSign(
            name: "Truck Inspection Station",
            description: "Commercial vehicles must pull in for inspection ahead.",
            category: .regulatory,
            imageName: "sign_truck_inspection",
            tip: "Passenger vehicles are not required to stop at inspection stations."
        ),
        RoadSign(
            name: "Weight Limit",
            description: "The maximum weight allowed on this road or bridge is shown in tonnes.",
            category: .regulatory,
            imageName: "sign_weight_limit",
            tip: "Exceeding the weight limit can damage road surfaces and bridges, and carries significant fines."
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
        RoadSign(
            name: "Obstruction Ahead",
            description: "An obstruction is in the road ahead. You may pass on either side.",
            category: .warning,
            imageName: "sign_obstruction",
            tip: "Usually a median nose or traffic island. Look for arrow boards indicating which side to pass."
        ),
        RoadSign(
            name: "Photo Enforced",
            description: "This area is monitored by a speed or red-light camera.",
            category: .warning,
            imageName: "sign_photo_enforced",
            tip: "Photo enforcement tickets are mailed to the registered vehicle owner. Slow down."
        ),
        RoadSign(
            name: "Speed Photo Enforced",
            description: "Your speed is being monitored by an automated camera in this zone.",
            category: .warning,
            imageName: "sign_photo_speed_enforced",
            tip: "Common in school zones and construction zones across Saskatchewan."
        ),
        RoadSign(
            name: "Stop Sign Ahead",
            description: "A stop sign is coming up. Begin slowing down now.",
            category: .warning,
            imageName: "sign_stop_ahead",
            tip: "Used where the stop sign may not be visible until you are too close to stop safely."
        ),
        RoadSign(
            name: "Road Narrows",
            description: "The road becomes narrower ahead. Be prepared for less space.",
            category: .warning,
            imageName: "sign_road_narrows",
            tip: "Slow down and be prepared to yield to oncoming traffic on single-lane sections."
        ),
        RoadSign(
            name: "Narrow Bridge Ahead",
            description: "The bridge ahead is narrower than the road. Proceed with caution.",
            category: .warning,
            imageName: "sign_narrow_bridge",
            tip: "You may need to yield to oncoming traffic. Do not attempt to pass on a narrow bridge."
        ),
        RoadSign(
            name: "Lane Ends",
            description: "Your lane ends ahead. Merge safely into the continuing lane.",
            category: .warning,
            imageName: "sign_lane_ends",
            tip: "Merge early and smoothly — don't race to the merge point."
        ),
        RoadSign(
            name: "Reverse Curve",
            description: "Two consecutive curves in opposite directions are ahead.",
            category: .warning,
            imageName: "sign_reverse_curve",
            tip: "Slow down before the first curve — you won't have time to brake between the two."
        ),
        RoadSign(
            name: "Sharp Curve Ahead",
            description: "A sharper-than-normal curve is ahead. Reduce your speed significantly.",
            category: .warning,
            imageName: "sign_sharp_curve",
            tip: "Sharp curves are the number one location for loss-of-control accidents on rural roads."
        ),
        RoadSign(
            name: "Underpass Clearance",
            description: "Maximum vehicle height allowed under the upcoming bridge is shown.",
            category: .warning,
            imageName: "sign_underpass",
            tip: "If your vehicle exceeds the clearance height, find an alternate route immediately."
        ),
        RoadSign(
            name: "Hidden Intersection",
            description: "A concealed intersection is ahead. A vehicle may pull out unexpectedly.",
            category: .warning,
            imageName: "sign_hidden_intersection",
            tip: "Reduce speed and be prepared to brake — the crossing driver may not see you."
        ),
        RoadSign(
            name: "Added Lane",
            description: "An additional lane is joining the road from a side road ahead.",
            category: .warning,
            imageName: "sign_added_lane",
            tip: "Unlike a merge, traffic joining via an added lane does not need to yield immediately."
        ),
        RoadSign(
            name: "Road Ends",
            description: "The road ends ahead. A checkerboard pattern marks a dead end or barrier.",
            category: .warning,
            imageName: "sign_checkerboard",
            tip: "Often placed at the end of a road that drops off, floods, or is not maintained."
        ),
        RoadSign(
            name: "Pavement Ends",
            description: "The paved surface ends ahead. The road becomes gravel or dirt.",
            category: .warning,
            imageName: "sign_pavement_ends",
            tip: "Reduce speed before the surface change — gravel requires more braking distance."
        ),
        RoadSign(
            name: "Surface Subject to Icing",
            description: "This road section is prone to ice formation even when other roads are clear.",
            category: .warning,
            imageName: "sign_icing",
            tip: "Common on bridges and shaded sections. Black ice forms here first — slow down."
        ),
        RoadSign(
            name: "Snowmobile Crossing",
            description: "Snowmobiles frequently cross this road in winter.",
            category: .warning,
            imageName: "sign_snowmobile_crossing",
            tip: "Common on rural Saskatchewan roads near trails. Watch for snowmobiles at dusk and dawn."
        ),
        RoadSign(
            name: "Cattle Crossing",
            description: "Livestock may be crossing or on the road ahead.",
            category: .warning,
            imageName: "sign_cattle_crossing",
            tip: "A cow on the road at night is nearly invisible. Slow down in cattle country."
        ),
        RoadSign(
            name: "Playground Zone Ahead",
            description: "A playground zone is ahead. Speed reduces to 30 km/h from sunrise to sunset.",
            category: .warning,
            imageName: "sign_playground",
            tip: "Playground zones are active sunrise to sunset every day — not just school hours."
        ),
        RoadSign(
            name: "School Bus Stop Ahead",
            description: "A school bus stop is ahead. Be prepared to stop for a stopped bus with flashing lights.",
            category: .warning,
            imageName: "sign_school_bus_stop",
            tip: "You must stop for a school bus with red lights flashing in both directions on undivided roads."
        ),
        RoadSign(
            name: "Chevron",
            description: "The road curves sharply in the direction shown. Follow the arrows.",
            category: .warning,
            imageName: "sign_chevron",
            tip: "Multiple chevrons in a row indicate a very sharp curve. Slow down significantly."
        ),
        RoadSign(
            name: "Slow Moving Vehicle",
            description: "A slow-moving vehicle such as farm equipment may be ahead on the road.",
            category: .warning,
            imageName: "sign_slow_moving_vehicle",
            tip: "Farm equipment can travel as slowly as 15–20 km/h. Allow plenty of following distance."
        ),
        RoadSign(
            name: "Hazard Near Edge",
            description: "A hazard or drop-off is close to the edge of the road.",
            category: .warning,
            imageName: "sign_hazard_edge",
            tip: "Keep well away from the edge — the shoulder may be soft or the drop sudden."
        ),
        RoadSign(
            name: "Overdimension Load",
            description: "An oversized load vehicle is operating on this road.",
            category: .warning,
            imageName: "sign_overdimension",
            tip: "Overdimension loads may occupy more than one lane. Give them as much space as possible."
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
        RoadSign(
            name: "Community Services",
            description: "Indicates upcoming services available in the next community.",
            category: .information,
            imageName: "sign_community",
            tip: "These advance signs give you time to decide whether to exit before reaching the community."
        ),
        RoadSign(
            name: "Telephone",
            description: "A public telephone is available nearby.",
            category: .information,
            imageName: "sign_telephone",
            tip: "Less common now due to mobile phones, but still found at rest areas and remote locations."
        ),
        RoadSign(
            name: "Picnic Area",
            description: "A picnic area with facilities is ahead.",
            category: .information,
            imageName: "sign_picnic",
            tip: "Saskatchewan's picnic areas are often alongside rivers and lakes — great stops on long drives."
        ),
        RoadSign(
            name: "Accommodation",
            description: "Hotel, motel, or lodging is available ahead or nearby.",
            category: .information,
            imageName: "sign_accommodation",
            tip: "Look for these signs when approaching towns on long highway drives."
        ),
        RoadSign(
            name: "Trailer Facilities",
            description: "Facilities suitable for trailers and RVs are available nearby.",
            category: .information,
            imageName: "sign_trailer",
            tip: "Indicates the facility has space and hookups for larger vehicles."
        ),
        RoadSign(
            name: "Swimming",
            description: "A swimming area or beach is nearby.",
            category: .information,
            imageName: "sign_swimming",
            tip: "Common near Saskatchewan's many lakes and provincial parks in summer."
        ),
        RoadSign(
            name: "Golf Course",
            description: "A golf course is located nearby.",
            category: .information,
            imageName: "sign_golf",
            tip: "Saskatchewan has over 250 golf courses — these signs are common on provincial highways."
        ),
        RoadSign(
            name: "Police",
            description: "A police station or detachment is located nearby.",
            category: .information,
            imageName: "sign_police",
            tip: "RCMP detachments serve most rural Saskatchewan communities."
        ),
        RoadSign(
            name: "Museum",
            description: "A museum or historic site is located nearby.",
            category: .information,
            imageName: "sign_museum",
            tip: "Saskatchewan has many heritage museums along its highway corridors."
        ),
    ]
}

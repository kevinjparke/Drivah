//
//  LessonContent.swift
//  Drivah
//
//  All lesson text, condensed from the SGI Driver's Handbook 2025–26.
//  Keep this file focused on content only — no logic, no views.
//

import Foundation

extension Lesson {

    // MARK: GDL Program
    static let gdlProgram = Lesson(id: "gdl", title: "GDL Program", icon: "graduationcap.fill", colorHex: "#1E8449", readMinutes: 4, sections: [
        LessonSection("Saskatchewan's GDL program has three stages. Age minimum is 16 (or 15 in an approved high school driver education program).\n★ Driving is a privilege, not a right.", heading: "What is GDL?"),
        LessonSection("Hold Class 7 for at least 9 months. A licensed driver (21+, full Class 5) must sit in the front passenger seat at all times.\n• Zero blood alcohol or drug content\n• No cellphone use — hands-free or otherwise\n• Midnight–5 am: passengers limited to immediate family", heading: "Stage 1 — Class 7 Learner"),
        LessonSection("After passing the Class 5 road test. Drive incident-free for 6 months to advance.\n• Zero BAC/drug content\n• No cellphone use\n• Midnight–5 am: passengers limited to immediate family\n• No supervising driver required", heading: "Stage 2 — Class 5 Novice 1"),
        LessonSection("Drive incident-free for 12 months to earn a full Class 5. Any at-fault collision, conviction, or suspension restarts the 12-month clock.\n• Zero BAC/drug content\n• No cellphone use\n• No passenger or hour restrictions", heading: "Stage 3 — Class 5 Novice 2"),
        LessonSection("★ 9 months (Learner) + 6 months (Novice 1) + 12 months (Novice 2) = 27 months minimum to a full Class 5.", heading: "Minimum Timeline"),
        LessonSection("30 questions — 25 rules of the road, 5 road sign ID. You need 24/30 (80%) to pass. Available in multiple languages at any SGI motor licence issuer.", heading: "The Knowledge Test"),
    ])

    // MARK: Speed Limits
    static let speedLimits = Lesson(id: "speed", title: "Speed Limits", icon: "speedometer", colorHex: "#E74C3C", readMinutes: 3, sections: [
        LessonSection("★ Speed limits are maximums for ideal conditions — not targets. Driving too fast for weather or traffic is an offence even below the posted limit.", heading: "The Core Rule"),
        LessonSection("• Residential areas: 50 km/h\n• Rural highways: 100 km/h (some sections posted at 110)\n• Minimum freeway speed: 60 km/h", heading: "Default Limits"),
        LessonSection("School zones: 30 km/h when children are present (school days). Playground zones: 30 km/h from sunrise to sunset every day, year-round.\n• Fines are doubled in both zones", heading: "School & Playground Zones", signs: ["sign_school_zone", "sign_playground"]),
        LessonSection("Fines for speeding are doubled in work zones — even when no workers are present. Tripled when passing highway workers actively on the road.", heading: "Work Zones", signs: ["sign_work_zone_speed"]),
        LessonSection("★ Slow to 60 km/h when passing any stopped emergency vehicle or highway equipment with flashing lights.", heading: "Emergency & Highway Workers"),
    ])

    // MARK: Traffic Signs
    static let trafficSigns = Lesson(id: "signs", title: "Traffic Signs", icon: "signpost.right.fill", colorHex: "#F39C12", readMinutes: 5, sections: [
        LessonSection("A sign's shape and colour tell you its purpose before you can read it. Knowing both lets you react sooner.", heading: "Shapes & Colours"),
        LessonSection("• Octagon — STOP only\n• Inverted triangle — YIELD only\n• Pentagon — school zones only\n• Diamond — warning (hazard ahead)\n• Rectangle — regulatory or information\n• Circle — railway crossing advance warning", heading: "Six Sign Shapes"),
        LessonSection("• Red — prohibitions (stop, no entry, no turn)\n• Yellow — warning and caution\n• Orange — construction zones\n• Green — direction and distance\n• Blue — services (hospital, fuel, rest)\n• White — regulatory (speed limits, lane rules)\n• Brown — recreation and cultural sites\n• Fluorescent yellow-green — pedestrian, school, cyclist areas", heading: "Standard Colours"),
        LessonSection("Regulatory signs are law — not suggestions. Ignoring one is a traffic offence.\n• Stop (red octagon) — full stop required\n• Yield (inverted triangle) — slow and give way; stop if necessary\n• No entry — do not enter this road\n• Speed limit — maximum permitted speed", heading: "Regulatory Signs", signs: ["sign_stop", "sign_yield", "sign_no_entry", "sign_speed_50", "sign_no_passing"]),
        LessonSection("Yellow diamonds alert you to hazards ahead — not rules. Act on them by reducing speed and increasing alertness.", heading: "Warning Signs", signs: ["sign_curve_ahead", "sign_slippery_road", "sign_railway_crossing", "sign_pedestrian_crossing", "sign_animal_crossing"]),
        LessonSection("Blue and white information signs show nearby services. Not regulatory — you are not required to follow them.\n★ On Saskatchewan highways, gas stations can be 100+ km apart. Watch for fuel signs.", heading: "Information Signs", signs: ["sign_hospital", "sign_gas_station", "sign_rest_area"]),
    ])

    // MARK: Traffic Signals
    static let trafficSignals = Lesson(id: "signals", title: "Traffic Signals", icon: "light.beacon.max.fill", colorHex: "#16A085", readMinutes: 3, sections: [
        LessonSection("You may go — but check the intersection is clear first. Green doesn't automatically grant right of way. Yield to oncoming traffic when turning left.", heading: "Green Light"),
        LessonSection("★ Stop before the line or crosswalk if you can do so safely. Never speed up to beat a yellow light.", heading: "Yellow (Amber) Light"),
        LessonSection("Stop completely. After a full stop you may:\n• Turn right on red, unless signed otherwise\n• Turn left from a one-way onto a one-way, unless signed otherwise\n• Always yield to pedestrians and cross-traffic before turning", heading: "Red Light"),
        LessonSection("A flashing green left-turn arrow means oncoming traffic is stopped — protected turn window. Still yield to pedestrians in the crosswalk you're turning into.", heading: "Protected Left-Turn Arrow"),
        LessonSection("• Flashing red — stop completely, then proceed when safe (treat as stop sign)\n• Flashing yellow — slow down and proceed with caution\n• Walk signal — pedestrians may cross\n• Flashing don't-walk — finish crossing if started, don't begin if not\n• U-turns at signals only where a sign permits", heading: "Flashing Lights & Pedestrians"),
    ])

    // MARK: Right of Way
    static let rightOfWay = Lesson(id: "rightofway", title: "Right of Way", icon: "arrow.triangle.branch", colorHex: "#27AE60", readMinutes: 4, sections: [
        LessonSection("Right of way is yielded, not taken. When in doubt, yield — it is always better to yield unnecessarily than to cause a collision.", heading: "The Golden Rule"),
        LessonSection("★ No sign, no signal? Yield to the vehicle on your right. Simultaneous arrival: vehicle on the right goes first.", heading: "Uncontrolled Intersections"),
        LessonSection("First to stop goes first. Simultaneous arrival: yield to the vehicle on your right.\n★ A rolling stop is illegal — and an automatic road test fail.", heading: "Four-Way Stops"),
        LessonSection("★ Turning left on green = yield to oncoming traffic going straight AND pedestrians crossing the street you're turning into.", heading: "Turning Left at Green"),
        LessonSection("Pedestrians in any crosswalk — marked or unmarked — always have the right of way.\n• An unmarked crosswalk exists at every intersection\n• Wait until they fully clear your lane\n• Never pass a vehicle stopped at a crosswalk", heading: "Pedestrians"),
        LessonSection("Traffic already inside has the right of way. Yield before entering. Travel counterclockwise. Signal right before your exit.", heading: "Roundabouts"),
    ])

    // MARK: Distracted Driving
    static let distractedDriving = Lesson(id: "distracted", title: "Distracted Driving", icon: "iphone.slash", colorHex: "#C0392B", readMinutes: 3, sections: [
        LessonSection("Distracted driving causes ~3,480 collisions per year in Saskatchewan — 754 injuries and 15 deaths annually (2019–2023).\n★ At 100 km/h, a 2-second phone glance = 55 metres driven blind.", heading: "The Numbers"),
        LessonSection("• Holding, viewing, or manipulating a hand-held phone\n• Eating or drinking while driving\n• Adjusting radio, GPS, or climate controls\n• Looking at things outside the vehicle\n• Grooming or applying makeup", heading: "What Counts"),
        LessonSection("Hand-held phone use is prohibited at all times — including at red lights. Calling 9-1-1 is always permitted. Experienced (graduated) Class 5 drivers may use hands-free if voice-activated or one-touch and mounted on dash, visor, or cradle.", heading: "Rules: All Drivers"),
        LessonSection("★ GDL drivers: zero phone use, zero exceptions. Not even a mounted hands-free device.", heading: "Rules: GDL Drivers"),
        LessonSection("• First offence: fine\n• Second offence within 12 months: 7-day vehicle impoundment (even a borrowed vehicle)", heading: "Penalties"),
    ])

    // MARK: Impaired Driving
    static let impairedDriving = Lesson(id: "impaired", title: "Impaired Driving", icon: "exclamationmark.octagon.fill", colorHex: "#922B21", readMinutes: 4, sections: [
        LessonSection("Saskatchewan has two layers of law: the provincial Traffic Safety Act and the federal Criminal Code. Drug impairment is treated identically to alcohol.", heading: "Overview"),
        LessonSection("• GDL drivers and drivers 21 and under: zero — any detectable amount triggers suspension\n• Experienced drivers at .04–.08: roadside administrative suspension\n• Any driver at .08+: Criminal Code offence (criminal record)\n★ At .05–.09 BAC you are 11× more likely to crash. At .10+, 48× more likely.", heading: "BAC Limits"),
        LessonSection("First offence (any detectable alcohol or drug): 60-day suspension + 3-day vehicle impoundment. No exceptions.", heading: "GDL Penalties"),
        LessonSection("Includes marijuana, prescription medication, and over-the-counter drugs that affect driving ability.\n★ Combining alcohol and drugs multiplies impairment — the effect is exponential, not additive.", heading: "Drugs & Driving"),
        LessonSection("Only time eliminates alcohol. The liver processes roughly one standard drink per hour. Coffee, water, food, and sleep do not lower BAC.", heading: "The Only Cure"),
    ])

    // MARK: Sharing the Road
    static let sharingTheRoad = Lesson(id: "sharing", title: "Sharing the Road", icon: "car.2.fill", colorHex: "#1A5276", readMinutes: 4, sections: [
        LessonSection("When a school bus has red lights flashing and its stop arm extended, you must stop in both directions on an undivided road.\n• Stop no closer than 5 m from the bus\n• Wait until red lights are off and the stop arm retracted\n• Divided highway: same-side traffic only must stop\n• Minimum fine for passing a stopped bus: $360", heading: "School Buses", signs: ["sign_school_bus_stop"]),
        LessonSection("Pull as far right as possible and stop. Do not enter the next intersection until the vehicle has passed. Pass stopped emergency vehicles on the highway at 60 km/h maximum.", heading: "Emergency Vehicles"),
        LessonSection("★ If you can't see the truck's mirrors, the driver can't see you. Never linger in the 'no-zone' — the blind spots in front, behind, and both sides of large trucks.", heading: "Large Trucks"),
        LessonSection("Never move into the same lane beside a motorcycle — it is illegal and extremely dangerous.\n• Pass motorcycles with full clearance, same as any vehicle\n• Motorcyclists may ride anywhere in their lane — all positions are legal\n• Always shoulder-check near motorcycles — they're harder to spot", heading: "Motorcyclists"),
        LessonSection("★ Drivers must yield to a transit bus signalling to re-enter traffic from a bus stop on roads posted at 60 km/h or under. This is law.", heading: "Transit Buses"),
    ])

    // MARK: Passing & Lane Changes
    static let passingAndLanes = Lesson(id: "passing", title: "Passing & Lanes", icon: "arrow.left.and.right.square.fill", colorHex: "#7D3C98", readMinutes: 3, sections: [
        LessonSection("Every lane change requires the same sequence:\n• 1. Signal\n• 2. Check mirrors\n• 3. Shoulder-check the blind spot\n• 4. Move only when clear\n★ Mirrors have blind spots. A shoulder check is mandatory — always.", heading: "The Sequence"),
        LessonSection("• Solid yellow centre line — no passing\n• Broken yellow — passing permitted when safe\n• Double solid yellow — never cross\n• Solid white — do not cross (same-direction separation)\n• Broken white — may cross with caution", heading: "Road Markings"),
        LessonSection("Never pass at:\n• Solid or double solid yellow lines\n• Crests of hills\n• Curves with limited sight distance\n• Intersections or railway crossings\n• Where signs prohibit it", heading: "When Not to Pass", signs: ["sign_no_passing", "sign_do_not_pass"]),
        LessonSection("Signal 30 m in advance under 60 km/h. Signal 150 m in advance at highway speeds.", heading: "Signalling Distances"),
        LessonSection("In construction zones where two lanes merge to one, use both lanes to the merge point then alternate. Merging early causes more congestion, not less.", heading: "Zipper Merge"),
    ])

    // MARK: Parking Rules
    static let parkingRules = Lesson(id: "parking", title: "Parking Rules", icon: "parkingsign.circle.fill", colorHex: "#2980B9", readMinutes: 3, sections: [
        LessonSection("• 3 m from a fire hydrant (either side)\n• 5 m from an intersection\n• Not in front of driveways, bus stops, or crosswalks\n• Never in a yellow-curb zone (no parking at any time)", heading: "Required Clearances"),
        LessonSection("Position wheels so if the parking brake fails, the car rolls into the curb — not into traffic.\n• Facing downhill: wheels toward the curb\n• Facing uphill with a curb: wheels away from the curb\n• Facing uphill without a curb: wheels toward the road edge\n★ Always apply the parking brake regardless.", heading: "Parking on a Hill"),
        LessonSection("Hazard lights or reflectors are mandatory when stopped on rural roads or highways at night. Stop at least 30 m from any vehicle on the opposite side.", heading: "Rural Roads at Night"),
    ])

    // MARK: Winter Driving
    static let winterDriving = Lesson(id: "winter", title: "Winter Driving", icon: "snowflake", colorHex: "#2471A3", readMinutes: 4, sections: [
        LessonSection("November and December have the highest collision rates in Saskatchewan. The leading cause: failing to adjust speed and following distance for conditions.\n★ Everything takes longer on ice — adjust before you need to, not after.", heading: "The Reality"),
        LessonSection("A thin, nearly transparent layer of ice that looks like wet pavement. Most common on bridges, overpasses, and shaded sections.\n• Do not use cruise control where black ice may be present\n• If you hit it: don't brake sharply or jerk the wheel", heading: "Black Ice"),
        LessonSection("• Gentle acceleration — spinning wheels lose traction\n• Gentle braking — smooth pressure, not stomping\n• Small, smooth steering — jerky inputs cause skids\n★ First snowfalls: use a 5-second following distance. Dry pavement: 3 seconds. Slippery: 5+ seconds.", heading: "Technique & Following Distance"),
        LessonSection("In fog, blowing snow, or heavy rain: use low beams. High beams reflect off precipitation and reduce how far you can see.", heading: "Visibility"),
        LessonSection("Stay with your vehicle — it's easier to find than a person in a whiteout.\n• Run the engine periodically for heat; open a window slightly for fresh air\n• Keep emergency supplies: blanket, candles, food, shovel, sand\n• Attach a bright cloth to the antenna as a distress signal", heading: "If You Get Stranded"),
    ])
}

import Foundation

func constructionAtelier(_ id: String) -> [Trace] {
    func rayons(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ n: Int) -> [Trace] {
        (0..<n).flatMap { (i: Int) -> [Trace] in
            let a: CGFloat = CGFloat(i) / CGFloat(n) * 2 * CGFloat.pi
            return Trace.accents(.trait((x, y), (x + r * cos(a), y + r * sin(a))))
        }
    }
    let axeVertical = Trace.accents(.trait((500, 40), (500, 715)))
    switch id {
    case "monarque": return axeVertical + Trace.accents(.trait((500, 370), (905, 60)), .trait((500, 370), (95, 60)), .trait((500, 400), (780, 660)), .trait((500, 400), (220, 660)), .trait((95, 60), (905, 60)), .trait((185, 520), (815, 520)))
    case "grand-duc": return axeVertical + Trace.accents(.rond(500, 440, 180, 215), .rond(500, 225, 155, 122), .trait((345, 215), (655, 215)), .rond(428, 215, 74, 74), .rond(572, 215, 74, 74))
    case "mannequin": return Trace.accents(.rond(506, 88, 46, 62), .trait((425, 205), (580, 205)), .trait((470, 425), (530, 425)), .souple((506, 88), (502, 205), (500, 348), (500, 425)),
            .trait((425, 205), (330, 270), (300, 160)), .trait((580, 205), (680, 255), (760, 175)), .trait((470, 425), (420, 535), (335, 615)), .trait((530, 425), (625, 510), (600, 645)))
    case "portrait-ombre": return axeVertical + Trace.accents(.rond(500, 330, 155, 235), .trait((330, 326), (670, 326)), .trait((380, 436), (620, 436)), .trait((400, 498), (600, 498)))
    case "plume": return Trace.accents(.souple((130, 690), (230, 590), (380, 460), (540, 330), (700, 200), (850, 80)), .ovale(560, 325, 370, 95, angle: -0.68))
    case "pomme-de-pin": return axeVertical + Trace.accents(.souple(ferme: true, (500, 160), (610, 220), (650, 370), (610, 560), (500, 700), (390, 560), (350, 370), (390, 220)),
            .souple((390, 225), (520, 330), (640, 440)), .souple((355, 370), (480, 490), (590, 585)), .souple((610, 225), (480, 330), (360, 440)), .souple((645, 370), (520, 490), (410, 585)))
    case "arbre": return Trace.accents(.trait((490, 695), (492, 435)), .rond(500, 285, 330, 260), .trait((492, 435), (330, 215)), .trait((492, 435), (650, 215)))
    case "montgolfiere": return Trace.accents(.trait((470, 25), (470, 670)), .rond(470, 245, 215, 205), .trait((263, 300), (415, 520)), .trait((677, 300), (525, 520)))
    case "moulin": return Trace.accents(.trait((490, 40), (490, 690)), .rond(490, 238, 215, 215), .trait((294, 151), (686, 325)), .trait((577, 42), (403, 434)), .trait((405, 280), (360, 660)), .trait((575, 280), (620, 660)))
    case "solides": return Trace.accents(.trait((725, 100), (725, 460)), .rond(725, 430, 110, 30), .trait((390, 110), (390, 420)), .rond(390, 385, 90, 26), .rond(780, 545, 100, 100), .trait((230, 415), (225, 575), (100, 615)), .trait((225, 575), (345, 600)))
    case "violon": return axeVertical + Trace.accents(.rond(500, 385, 112, 74), .rond(500, 635, 150, 89), .trait((420, 505), (580, 505)), .trait((378, 448), (622, 448)), .trait((364, 560), (636, 560)))
    case "nef": return rayons(500, 430, 300, 8) + Trace.accents(.trait((70, 715), (930, 715)), .trait((70, 300), (930, 300)), .trait((70, 300), (500, 430), (930, 300)), .trait((70, 715), (500, 430), (930, 715)))
    case "horlogerie": return Trace.accents(.rond(480, 375, 340, 340), .rond(385, 330, 150, 150), .rond(611.4, 247.4, 90, 90), .rond(629.6, 397.3, 60, 60), .trait((385, 330), (611.4, 247.4), (629.6, 397.3)))
    default: return []
    }
}

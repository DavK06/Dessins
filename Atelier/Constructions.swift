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
    case "chibi": return axeVertical + Trace.accents(.rond(500, 270, 205, 190), .trait((330, 315), (670, 315)), .trait((500, 455), (400, 640), (600, 640), (500, 455)), .trait((350, 715), (650, 715)), .trait((350, 65), (650, 65)))
    case "expressions": return [(270, 195), (730, 195), (270, 570), (730, 570)].flatMap { (c: (CGFloat, CGFloat)) -> [Trace] in Trace.accents(.rond(c.0, c.1, 122, 125), .trait((c.0, c.1 - 125), (c.0, c.1 + 145)), .trait((c.0 - 122, c.1 + 15), (c.0 + 122, c.1 + 15))) }
    case "heros": return axeVertical + Trace.accents(.rond(500, 265, 165, 185), .trait((345, 330), (655, 330)), .trait((460, 400), (540, 400)), .trait((345, 340), (420, 465), (500, 515), (580, 465), (655, 340)), .trait((235, 650), (765, 650)))
    case "regards": return [140, 385, 620].flatMap { (y: CGFloat) -> [Trace] in Trace.accents(.trait((60, y), (460, y)), .trait((540, y), (940, y)), .rond(160, y, 66, 60), .rond(360, y, 66, 60), .rond(640, y, 66, 60), .rond(840, y, 66, 60)) }
    case "eleve": return axeVertical + Trace.accents(.rond(500, 265, 165, 185), .trait((345, 330), (655, 330)), .trait((345, 340), (420, 455), (500, 500), (580, 455), (655, 340)), .souple(ferme: true, (500, 45), (725, 190), (755, 640), (500, 740), (245, 640), (275, 190)), .trait((330, 605), (670, 605)))
    case "mecha": return axeVertical + Trace.accents(.trait((370, 175), (630, 175), (645, 300), (560, 478), (440, 478), (355, 300), (370, 175)), .trait((355, 290), (645, 290)), .rectangle(30, 430, 295, 312), .rectangle(675, 430, 295, 312), .rectangle(265, 520, 470, 222))
    case "sabreuse": return Trace.accents(.souple((590, 90), (555, 225), (500, 400), (330, 490), (150, 605)), .rond(575, 130, 68, 85), .trait((500, 240), (620, 250)), .trait((430, 395), (570, 405)), .trait((500, 400), (690, 455), (645, 640)), .trait((500, 250), (510, 380), (655, 348)), .trait((610, 245), (700, 305)), .trait((650, 355), (955, 20)))
    case "planche": return Trace.accents(.rectangle(30, 25, 470, 270), .rectangle(520, 25, 450, 270), .rectangle(30, 315, 610, 410), .rectangle(660, 315, 310, 410), .trait((520, 165), (970, 165)), .souple((400, 330), (330, 540), (100, 680)), .rond(815, 470, 108, 125), .trait((815, 325), (815, 715)))
    case "graffiti": return Trace.accents(.trait((115, 270), (160, 500), (220, 345), (280, 500), (330, 270)), .rond(500, 385, 90, 115), .trait((670, 250), (715, 480), (775, 325), (835, 480), (885, 250)), .trait((60, 570), (940, 540)))
    case "chat-motifs": return axeVertical + Trace.accents(.rond(500, 230, 165, 140), .souple(ferme: true, (500, 340), (640, 430), (690, 600), (650, 710), (350, 710), (310, 600), (360, 430)), .trait((340, 200), (335, 60), (430, 110)), .trait((660, 200), (665, 60), (570, 110)))
    case "vase-feuilles": return Trace.accents(.trait((505, 700), (505, 470)), .trait((490, 480), (270, 90)), .trait((505, 480), (560, 35)), .trait((520, 480), (820, 170)), .trait((495, 440), (170, 340)), .trait((515, 450), (850, 470)), .rond(505, 625, 115, 78))
    case "une-ligne": return Trace.accents(.rond(460, 240, 175, 165), .trait((590, 200), (590, 560)), .trait((400, 290), (640, 290)), .trait((400, 385), (640, 385)), .trait((400, 455), (640, 455)))
    case "renard": return axeVertical + Trace.accents(.trait((230, 230), (770, 230)), .trait((180, 430), (820, 430)), .trait((180, 430), (500, 690), (820, 430)), .trait((230, 230), (270, 20), (410, 190)), .trait((770, 230), (730, 20), (590, 190)))
    case "damier": return axeVertical + Trace.accents(.rond(500, 375, 270, 270), .trait((115, 375), (885, 375)), .rectangle(115, 45, 770, 660))
    case "relief": return axeVertical + Trace.accents(.souple(ferme: true, (500, 55), (640, 130), (690, 340), (625, 560), (500, 670), (375, 560), (310, 340), (360, 130)), .trait((310, 340), (690, 340)), .trait((430, 455), (570, 455)), .trait((430, 520), (570, 520)))
    case "tour": return Trace.accents(.trait((480, 60), (480, 700)), .souple((325, 680), (370, 500), (345, 330), (395, 90)), .souple((625, 680), (570, 500), (600, 330), (570, 90)), .ovale(480, 675, 150, 22, angle: 0), .ovale(480, 85, 95, 20, angle: 0))
    case "escaliers":
        // Les trois directions de la grille isométrique.
        return Trace.accents(.trait((500, 720), (500, 30)), .trait((500, 600), (220, 438)), .trait((500, 600), (780, 438)), .trait((500, 330), (220, 492)), .trait((500, 330), (780, 492)), .trait((222, 438), (222, 600)), .trait((778, 400), (778, 600)))
    default: return []
    }
}

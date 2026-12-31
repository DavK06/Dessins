import Foundation

/// Outils pour les modèles détaillés.
extension Forme {
    /// Ovale incliné.
    static func ovale(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, angle: CGFloat) -> Forme {
        let c: CGFloat = cos(angle), s: CGFloat = sin(angle)
        return .ligne((0...40).map { (i: Int) -> CGPoint in
            let t: CGFloat = CGFloat(i) / 40 * 2 * CGFloat.pi
            let u: CGFloat = rx * cos(t), v: CGFloat = ry * sin(t)
            return CGPoint(x: x + u * c - v * s, y: y + u * s + v * c)
        })
    }
}

/// Volume allongé autour d'un axe : cou, queue, tentacule.
struct Tube {
    let axe: [CGPoint]
    let gauche: [CGPoint]
    let droite: [CGPoint]

    /// `rayons` est réparti régulièrement le long de l'axe.
    init(_ forme: Forme, rayons: [CGFloat]) {
        let p = forme.points
        axe = p
        var g: [CGPoint] = [], d: [CGPoint] = []
        for i in p.indices {
            let a = p[max(0, i - 1)], b = p[min(p.count - 1, i + 1)]
            let dx: CGFloat = b.x - a.x, dy: CGFloat = b.y - a.y
            let n: CGFloat = max(0.001, hypot(dx, dy))
            let place: CGFloat = CGFloat(i) / CGFloat(p.count - 1) * CGFloat(rayons.count - 1)
            let k = min(rayons.count - 2, Int(place))
            let r: CGFloat = rayons[k] + (rayons[k + 1] - rayons[k]) * (place - CGFloat(k))
            g.append(CGPoint(x: p[i].x + dy / n * r, y: p[i].y - dx / n * r))
            d.append(CGPoint(x: p[i].x - dy / n * r, y: p[i].y + dx / n * r))
        }
        gauche = g
        droite = d
    }

    var contour: Forme { .ligne(gauche + droite.reversed() + [gauche[0]]) }
}

extension Trace {
    /// Hachures à l'intérieur d'une forme fermée quelconque.
    static func hachurer(_ forme: Forme, angle: CGFloat, pas: CGFloat) -> [Trace] {
        let c: CGFloat = cos(angle), s: CGFloat = sin(angle)
        // Repère tourné : les hachures y sont horizontales.
        let p: [CGPoint] = forme.points.map { CGPoint(x: $0.x * c + $0.y * s, y: $0.y * c - $0.x * s) }
        guard let bas = p.map(\.y).min(), let haut = p.map(\.y).max(), let premier = p.first else { return [] }
        let suivants = Array(p.dropFirst()) + [premier]
        var sortie: [Trace] = []
        var y: CGFloat = bas + pas / 2
        while y < haut {
            var croisements: [CGFloat] = []
            for (a, b) in zip(p, suivants) where (a.y <= y) != (b.y <= y) {
                croisements.append(a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x))
            }
            croisements.sort()
            var i = 0
            while i + 1 < croisements.count {
                let u = croisements[i], v = croisements[i + 1]
                if v - u > 4 {
                    sortie.append(Trace(forme: .ligne([CGPoint(x: u * c - y * s, y: u * s + y * c),
                                                       CGPoint(x: v * c - y * s, y: v * s + y * c)]), encre: .hachure))
                }
                i += 2
            }
            y += pas
        }
        return sortie
    }

    static func fins(_ formes: Forme...) -> [Trace] { formes.map { Trace(forme: $0, encre: .hachure) } }
}

extension Galerie {
    private static func polaire(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ a: CGFloat) -> CGPoint {
        CGPoint(x: x + r * cos(a), y: y + r * sin(a))
    }

    private static func contient(_ forme: Forme, _ q: CGPoint) -> Bool {
        let p = forme.points
        var dedans = false
        for (a, b) in zip(p, Array(p.dropFirst()) + [p[0]]) where (a.y <= q.y) != (b.y <= q.y) {
            let x: CGFloat = a.x + (q.y - a.y) / (b.y - a.y) * (b.x - a.x)
            if x > q.x { dedans.toggle() }
        }
        return dedans
    }

    // MARK: 6-8 ans

    static let poissonTropical: [Trace] = {
        let corps = Forme.souple(ferme: true, (150, 385), (260, 260), (420, 190), (580, 215), (715, 340), (735, 385), (715, 430), (580, 545), (420, 570), (260, 500))
        let dorsale = Forme.souple(ferme: true, (330, 235), (400, 110), (560, 70), (690, 130), (670, 290), (540, 220), (420, 200))
        let ventrale = Forme.souple(ferme: true, (430, 560), (500, 660), (640, 690), (660, 570), (640, 490), (540, 550))
        let queue = Forme.souple(ferme: true, (715, 385), (800, 280), (930, 190), (890, 320), (870, 385), (890, 450), (930, 580), (800, 490))
        var t = Trace.pleine(dorsale) + Trace.pleine(ventrale) + Trace.pleine(queue)
        for i in 0..<7 {
            let k: CGFloat = CGFloat(i)
            t += Trace.fins(.trait((400 + k * 40, 205 + k * 7), (425 + k * 38, 112 + k * 6)), .trait((480 + k * 24, 552 - k * 5), (520 + k * 20, 645 + k * 3)))
            t += Trace.fins(.trait((745, 385 + (k - 3) * 9), (868, 385 + (k - 3) * 50)))
        }
        t += Trace.pleine(corps)
        for rang in 0..<14 {
            for i in 0..<9 {
                let x: CGFloat = 335 + CGFloat(rang) * 28
                let y: CGFloat = 200 + CGFloat(i) * 44 + (rang % 2 == 0 ? 0 : 22)
                let bouts = [CGPoint(x: x, y: y - 24), CGPoint(x: x + 30, y: y), CGPoint(x: x, y: y + 24)]
                if bouts.allSatisfy({ contient(corps, $0) }) {
                    t += Trace.fins(.arrondi((x, y - 22), (x + 30, y - 18), (x + 30, y + 18), (x, y + 22)))
                }
            }
        }
        t += Trace.traits(.arrondi((320, 232), (370, 330), (370, 440), (320, 530)), .rond(245, 345, 30, 32), .rond(240, 345, 13, 15),
                          .arrondi((155, 395), (185, 412), (205, 415), (222, 405)))
        return t + Trace.pleine(.souple(ferme: true, (375, 400), (470, 360), (520, 400), (500, 470), (430, 460)))
            + Trace.fins(.trait((395, 405), (500, 385)), .trait((395, 415), (510, 420)), .trait((400, 425), (490, 455)))
    }()

    static let pieuvre: [Trace] = {
        let axes: [Forme] = [
            .souple((430, 400), (330, 420), (220, 380), (120, 300), (90, 200), (140, 150), (180, 190)),
            .souple((440, 420), (340, 480), (230, 490), (120, 460), (70, 540), (110, 600), (155, 570)),
            .souple((460, 440), (390, 540), (300, 590), (220, 620), (190, 690), (250, 705), (270, 670)),
            .souple((485, 440), (470, 540), (420, 610), (400, 680), (440, 715), (470, 685))
        ]
        var t: [Trace] = []
        for cote in 0..<2 {
            for axe in axes {
                let tube = Tube(cote == 0 ? axe : axe.miroir, rayons: [40, 32, 25, 17, 11, 6])
                t += Trace.pleine(tube.contour)
                for i in stride(from: 14, to: tube.axe.count - 6, by: 7) {
                    let bord = cote == 0 ? tube.gauche[i] : tube.droite[i]
                    let p = tube.axe[i]
                    let r: CGFloat = hypot(bord.x - p.x, bord.y - p.y) * 0.34
                    t += Trace.traits(.rond(p.x + (bord.x - p.x) * 0.45, p.y + (bord.y - p.y) * 0.45, r, r))
                }
            }
        }
        let tete = Forme.souple(ferme: true, (500, 60), (625, 95), (680, 200), (650, 310), (600, 390), (580, 450), (500, 475), (420, 450), (400, 390), (350, 310), (320, 200), (375, 95))
        t += Trace.pleine(tete)
        t += paire(.rond(435, 335, 36, 42), .rond(440, 340, 17, 24), .arrondi((390, 290), (415, 268), (450, 268), (475, 288)), .rond(400, 170, 17, 21), .rond(445, 125, 11, 13), .rond(385, 230, 9, 11))
        return t + Trace.traits(.arrondi((455, 405), (480, 428), (520, 428), (545, 405)))
    }()

    static let paon: [Trace] = {
        let x0: CGFloat = 500, y0: CGFloat = 570
        var t: [Trace] = []
        let rangs: [(CGFloat, Int, CGFloat)] = [(430, 17, 46), (330, 14, 42), (235, 11, 36)]
        for (r, n, l) in rangs {
            for i in 0..<n {
                let a: CGFloat = CGFloat.pi * (1 + (CGFloat(i) + 0.5) / CGFloat(n))
                let p = polaire(x0, y0, r, a), coeur = polaire(x0, y0, r + 14, a)
                t += Trace.fins(.ligne([polaire(x0, y0, 80, a), polaire(x0, y0, r - l, a)]))
                t += Trace.pleine(.ovale(p.x, p.y, l * 1.35, l * 0.72, angle: a))
                t += Trace.traits(.ovale(coeur.x, coeur.y, l * 0.72, l * 0.44, angle: a), .ovale(coeur.x, coeur.y, l * 0.34, l * 0.22, angle: a))
            }
        }
        t += Trace.traits(.trait((470, 690), (465, 730), (435, 738)), .trait((465, 730), (490, 738)), .trait((530, 690), (535, 730), (510, 738)), .trait((535, 730), (565, 738)))
        t += Trace.pleine(.souple(ferme: true, (500, 300), (535, 330), (540, 430), (590, 520), (605, 620), (560, 695), (500, 710), (440, 695), (395, 620), (410, 520), (460, 430), (465, 330)))
        t += Trace.pleine(.rond(500, 300, 42, 40))
        for i in -2...2 {
            let bout = polaire(500, 270, 58, CGFloat(i) * 0.32 - CGFloat.pi / 2)
            t += Trace.traits(.trait((500, 264), (bout.x, bout.y))) + Trace.pleine(.rond(bout.x, bout.y, 9, 9))
        }
        for rang in 0..<4 {
            for i in 0..<(3 + rang % 2) {
                let x: CGFloat = 500 + (CGFloat(i) - CGFloat(2 + rang % 2) / 2) * 34, y: CGFloat = 470 + CGFloat(rang) * 34
                t += Trace.fins(.arrondi((x - 17, y), (x - 14, y + 24), (x + 14, y + 24), (x + 17, y)))
            }
        }
        return t + paire(.rond(482, 295, 6, 7), .souple((415, 530), (440, 590), (445, 640), (430, 685))) + Trace.pleine(.trait((488, 306), (512, 306), (500, 330), (488, 306)))
    }()

    static let tyrannosaure: [Trace] = {
        let corps = Forme.souple(ferme: true, (120, 215), (150, 165), (240, 125), (330, 130), (385, 180), (430, 255), (530, 285), (650, 330), (780, 395), (880, 410), (960, 375),
                                 (900, 455), (780, 480), (660, 500), (560, 520), (450, 500), (380, 430), (345, 340), (290, 295), (200, 300), (130, 280))
        var t = Trace.pleine(.membre((x: 640, y: 420, l: 55), (x: 675, y: 530, l: 32), (x: 640, y: 610, l: 17), (x: 655, y: 670, l: 16)))
        t += Trace.pleine(.souple(ferme: true, (635, 660), (675, 660), (680, 695), (590, 700), (585, 685)))
        t += Trace.pleine(corps)
        let dos = Forme.souple((330, 130), (385, 180), (430, 255), (530, 285), (650, 330), (780, 395), (880, 410)).points
        for i in stride(from: 4, to: dos.count - 4, by: 6) {
            let p = dos[i], q = dos[i + 4]
            let dx: CGFloat = q.x - p.x, dy: CGFloat = q.y - p.y
            t += Trace.pleine(.trait((p.x, p.y), (p.x + dx / 2 + dy * 0.8, p.y + dy / 2 - dx * 0.8), (q.x, q.y)))
        }
        t += Trace.pleine(.souple(ferme: true, (490, 380), (590, 370), (625, 450), (590, 540), (520, 590), (480, 540), (465, 450)))
        t += Trace.pleine(.membre((x: 545, y: 545, l: 38), (x: 500, y: 620, l: 20), (x: 520, y: 685, l: 19))) + [Trace(forme: .rond(545, 530, 36, 42), encre: .papier)]
        t += Trace.pleine(.souple(ferme: true, (500, 675), (540, 675), (545, 710), (440, 715), (430, 700)))
        t += Trace.traits(.trait((455, 712), (462, 692)), .trait((482, 713), (488, 692)), .trait((610, 698), (616, 680)))
        t += Trace.pleine(.souple(ferme: true, (400, 375), (430, 400), (390, 440), (330, 440), (318, 425), (365, 415)))
        t += Trace.traits(.trait((330, 440), (300, 455)), .trait((322, 428), (292, 430)))
        t += Trace.traits(.souple((125, 262), (190, 240), (260, 240), (320, 215)), .rond(270, 172, 15, 16), .rond(267, 173, 6, 8), .arrondi((240, 155), (262, 138), (290, 142), (305, 160)), .rond(148, 200, 6, 5))
        for i in 0..<8 {
            let x: CGFloat = 142 + CGFloat(i) * 21, y: CGFloat = 254 - CGFloat(min(i, 3)) * 4
            t += Trace.pleine(.trait((x, y), (x + 9, y + 24), (x + 18, y - 2)))
        }
        for i in 0..<6 {
            let x: CGFloat = 520 + CGFloat(i) * 62, y: CGFloat = 305 + CGFloat(i) * 21
            t += Trace.fins(.arrondi((x, y), (x + 14, y + 20), (x + 16, y + 38), (x + 6, y + 56)))
        }
        return t
    }()

    /// Tête de profil, tournée vers la gauche.
    private static func teteCheval(licorne: Bool) -> [Trace] {
        let tete = Forme.souple(ferme: true, (480, 150), (430, 200), (360, 290), (285, 390), (235, 470), (240, 520), (285, 545), (340, 525), (400, 470), (470, 430), (530, 440), (560, 520), (550, 640), (530, 735),
                                (840, 735), (830, 600), (780, 420), (700, 260), (600, 160))
        var t = Trace.pleine(.trait((560, 170), (595, 55), (620, 185))) + Trace.pleine(tete) + Trace.pleine(.souple(ferme: true, (490, 170), (500, 100), (530, 45), (560, 110), (550, 185)))
        t += Trace.traits(.souple((515, 160), (520, 115), (530, 80), (540, 120)))
        t += Trace.traits(.souple(ferme: true, (425, 262), (455, 240), (485, 255), (470, 282), (440, 285)), .rond(455, 263, 11, 13), .souple((410, 250), (445, 220), (495, 238)),
                          .souple((258, 465), (275, 450), (285, 465), (272, 480)), .souple((250, 518), (285, 508), (325, 488)), .souple((505, 270), (565, 330), (555, 410), (500, 432)), .souple((330, 350), (360, 380), (400, 385)))
        for i in 0..<9 {
            let k: CGFloat = CGFloat(i)
            let x: CGFloat = 545 + k * 31, y: CGFloat = 130 + k * 14 + k * k * 4.6
            let meche = Forme.souple(ferme: true, (x, y), (x + 60, y + 25), (x + 85 - k * 2, y + 110), (x + 45, y + 185), (x + 48, y + 105), (x + 15, y + 55))
            t += Trace.pleine(meche) + Trace.fins(.souple((x + 18, y + 22), (x + 60, y + 65), (x + 58, y + 140)))
        }
        t += Trace.pleine(.souple(ferme: true, (545, 125), (480, 140), (430, 190), (415, 235), (470, 205), (520, 190)))
        if licorne {
            t += Trace.pleine(.trait((432, 188), (300, 25), (470, 150)))
            for i in 1..<6 {
                let k: CGFloat = CGFloat(i) / 6
                t += Trace.traits(.arrondi((300 + 132 * k, 25 + 163 * k), (308 + 140 * k, 35 + 150 * k), (305 + 158 * k, 30 + 133 * k), (300 + 170 * k, 25 + 125 * k)))
            }
            t += Trace.traits(etoile(130, 160, 42), etoile(200, 320, 24), etoile(880, 130, 36), etoile(120, 620, 30), etoile(400, 650, 26))
        }
        return t
    }

    static let licorne: [Trace] = teteCheval(licorne: true)

    static let galion: [Trace] = {
        let coque = Forme.souple(ferme: false, (130, 420), (190, 430), (230, 500), (620, 505), (700, 480), (720, 360), (850, 350), (835, 470), (780, 600))
        let fond = Forme.ligne(coque.points + [CGPoint(x: 270, y: 600), CGPoint(x: 170, y: 510), CGPoint(x: 130, y: 420)])
        var t = Trace.traits(.trait((140, 425), (40, 375)))
        let mats: [(CGFloat, CGFloat, CGFloat)] = [(280, 130, 95), (470, 60, 120), (660, 140, 85)]
        for (x, haut, l) in mats {
            t += Trace.traits(.trait((x, 505), (x, haut)), .souple(ferme: true, (x, haut), (x + 35, haut - 12), (x + 70, haut), (x + 72, haut + 26), (x + 35, haut + 14), (x, haut + 28)))
            for k in 0..<2 {
                let y: CGFloat = haut + 45 + CGFloat(k) * (l + 32), w: CGFloat = l * (k == 0 ? 0.72 : 1), h: CGFloat = l + 8
                if y + h > 500 { continue }
                t += Trace.pleine(.ligne(Forme.arrondi((x - w, y), (x - w + 30, y + h * 0.3), (x - w + 30, y + h * 0.7), (x - w - 8, y + h)).points
                    + Forme.arrondi((x - w - 8, y + h), (x - w / 2, y + h - 26), (x + w / 2, y + h - 26), (x + w + 8, y + h)).points
                    + Forme.arrondi((x + w + 8, y + h), (x + w + 34, y + h * 0.7), (x + w + 34, y + h * 0.3), (x + w, y)).points + [CGPoint(x: x - w, y: y)]))
                t += Trace.fins(.arrondi((x - w / 3, y), (x - w / 3 + 20, y + h * 0.4), (x - w / 3 + 18, y + h * 0.7), (x - w / 3, y + h - 18)), .arrondi((x + w / 3, y), (x + w / 3 + 22, y + h * 0.4), (x + w / 3 + 20, y + h * 0.7), (x + w / 3, y + h - 18)))
            }
        }
        t += Trace.pleine(fond)
        t += Trace.traits(.souple((190, 520), (240, 540), (620, 545), (800, 520)), .souple((735, 395), (780, 392), (842, 388)))
        for i in 0..<6 { t += Trace.pleine(.rectangle(280 + CGFloat(i) * 70, 558, 28, 26)) }
        for i in 0..<3 { t += Trace.traits(.rectangle(738 + CGFloat(i) * 32, 410, 20, 30)) }
        return t + Trace.pleine(.ligne(Forme.vague(60, 630, longueur: 880, hauteur: 18, bosses: 6).points + [CGPoint(x: 940, y: 700), CGPoint(x: 60, y: 700), CGPoint(x: 60, y: 630)]))
            + [Trace(forme: .rectangle(50, 655, 900, 60), encre: .papier)] + Trace.traits(.vague(110, 685, longueur: 700, hauteur: 14, bosses: 5))
    }()

    // MARK: 9-12 ans

    static let cheval: [Trace] = teteCheval(licorne: false)

    static let loup: [Trace] = {
        let oreille = Forme.trait((345, 290), (300, 60), (455, 185), (345, 290))
        let creux = Forme.trait((352, 235), (325, 115), (420, 195), (352, 235))
        var t: [Trace] = []
        for o in [oreille, oreille.miroir] { t += Trace.pleine(o) }
        for c in [creux, creux.miroir] { t += Trace.traits(c) + Trace.hachurer(c, angle: 1.2, pas: 9) }
        let joue: [CGPoint] = [(455, 185), (345, 290), (270, 370), (305, 372), (235, 455), (285, 450), (240, 545), (305, 525), (300, 605), (360, 570), (375, 645), (430, 610), (460, 680), (500, 655)].map { CGPoint(x: $0.0, y: $0.1) }
        let autre: [CGPoint] = joue.reversed().map { CGPoint(x: 1000 - $0.x, y: $0.y) }
        t += Trace.pleine(.ligne(joue + autre + [joue[0]]))
        let oeil = Forme.souple(ferme: true, (365, 345), (400, 322), (452, 365), (405, 366))
        t += paire(oeil, .rond(413, 347, 14, 16), .souple((340, 335), (395, 298), (465, 350), (478, 395)),
                   .trait((478, 395), (440, 480), (425, 540)), .souple((500, 560), (470, 590), (425, 580), (405, 550)),
                   .souple((330, 400), (365, 440), (375, 500), (425, 545)))
        t += [Trace(forme: .rond(413, 347, 7, 9), encre: .aplat(0.9)), Trace(forme: .rond(587, 347, 7, 9), encre: .aplat(0.9))]
        let nez = Forme.souple(ferme: true, (455, 480), (500, 468), (545, 480), (530, 520), (500, 538), (470, 520))
        t += Trace.pleine(nez) + Trace.gris(0.75, nez) + Trace.traits(.trait((500, 538), (500, 562)), .souple((450, 598), (500, 618), (550, 598)))
        for i in 0..<7 {
            let k: CGFloat = CGFloat(i)
            t += (Trace.fins(.trait((470 - k * 5, 215 + k * 26), (478 - k * 3, 245 + k * 24))) + Trace.fins(.trait((495 - k * 1.5, 210 + k * 30), (497, 240 + k * 28)))).flatMap { [$0, Trace(forme: $0.forme.miroir, encre: $0.encre)] }
            let x: CGFloat = 288 + k * 11, y: CGFloat = 395 + k * 28
            t += Trace.fins(.trait((x, y), (x - 20, y + 36))).flatMap { [$0, Trace(forme: $0.forme.miroir, encre: $0.encre)] }
            t += Trace.fins(.trait((x + 32, y + 5), (x + 16, y + 40))).flatMap { [$0, Trace(forme: $0.forme.miroir, encre: $0.encre)] }
        }
        return t
    }()

    static let dragon: [Trace] = {
        let aile = Forme.ligne([(560, 400), (600, 210), (690, 60), (760, 110), (930, 130), (905, 200), (955, 300), (870, 290), (850, 390), (770, 340), (720, 430), (650, 380), (590, 440), (560, 400)].map { CGPoint(x: $0.0, y: $0.1) })
        var t = Trace.pleine(aile)
        for bout: (CGFloat, CGFloat) in [(930, 130), (955, 300), (850, 390), (720, 430)] {
            t += Trace.traits(.souple((690, 60), ((690 + bout.0) / 2 + 12, (60 + bout.1) / 2 - 22), bout))
        }
        t += Trace.pleine(.membre((x: 640, y: 560, l: 45), (x: 690, y: 630, l: 24), (x: 670, y: 690, l: 16)))
        let axe = Forme.souple((270, 200), (350, 190), (410, 250), (405, 340), (430, 440), (530, 530), (660, 560), (790, 580), (880, 540), (900, 470), (850, 455))
        let corps = Tube(axe, rayons: [42, 46, 52, 62, 88, 98, 72, 42, 24, 13, 4])
        for i in stride(from: 12, to: corps.gauche.count - 14, by: 6) {
            let p = corps.gauche[i], q = corps.gauche[i + 4], centre = corps.axe[i + 2]
            let m = CGPoint(x: (p.x + q.x) / 2, y: (p.y + q.y) / 2)
            let n: CGFloat = max(1, hypot(m.x - centre.x, m.y - centre.y))
            t += Trace.traits(.trait((p.x, p.y), (m.x + (m.x - centre.x) / n * 26, m.y + (m.y - centre.y) / n * 26), (q.x, q.y)))
        }
        t += Trace.pleine(corps.contour)
        for i in stride(from: 16, to: corps.droite.count - 20, by: 5) {
            let d = corps.droite[i], a = corps.axe[i]
            t += Trace.fins(.trait((d.x, d.y), (d.x + (a.x - d.x) * 0.55, d.y + (a.y - d.y) * 0.55 - 5)))
        }
        t += Trace.pleine(.membre((x: 520, y: 590, l: 42), (x: 480, y: 650, l: 24), (x: 500, y: 700, l: 18)))
        t += Trace.pleine(.souple(ferme: true, (480, 690), (525, 690), (530, 718), (435, 722), (440, 706))) + Trace.pleine(.souple(ferme: true, (655, 682), (690, 682), (695, 706), (615, 710), (618, 696)))
        t += Trace.pleine(.trait((300, 160), (400, 70), (345, 165))) + Trace.pleine(.trait((270, 150), (345, 45), (312, 158)))
        t += Trace.pleine(.souple(ferme: true, (345, 180), (300, 145), (225, 150), (150, 185), (85, 200), (75, 230), (130, 245), (95, 275), (120, 295), (210, 285), (300, 265), (350, 240)))
        t += Trace.traits(.souple((130, 245), (190, 235), (255, 238)), .souple(ferme: true, (222, 182), (250, 170), (268, 188), (242, 198)), .trait((215, 170), (278, 178)), .rond(105, 212, 6, 5))
        for i in 0..<5 {
            let x: CGFloat = 118 + CGFloat(i) * 25
            t += Trace.pleine(.trait((x, 242), (x + 7, 262), (x + 15, 239)))
        }
        return t + Trace.traits(.souple((78, 255), (50, 262), (55, 240)), .souple((350, 215), (385, 200), (372, 235), (400, 245), (360, 250)))
    }()

    static let astronaute: [Trace] = {
        var t = Trace.pleine(.rectangle(330, 300, 340, 260))
        t += Trace.silhouette(.souple(ferme: true, (390, 350), (610, 350), (640, 450), (620, 590), (380, 590), (360, 450)),
                              .membre((x: 440, y: 570, l: 52), (x: 430, y: 690, l: 45)), .membre((x: 560, y: 570, l: 52), (x: 570, y: 690, l: 45)))
        t += Trace.pleine(.rectangle(375, 670, 105, 52)) + Trace.pleine(.rectangle(520, 670, 105, 52))
        let brasGauche = Tube(.souple((385, 390), (300, 420), (240, 370), (215, 280)), rayons: [48, 44, 38, 34])
        let brasDroit = Tube(.souple((615, 390), (700, 450), (720, 530), (690, 590)), rayons: [48, 44, 38, 34])
        for bras in [brasGauche, brasDroit] {
            t += Trace.pleine(bras.contour)
            for i in [10, 20, 30] { t += Trace.traits(.ligne([bras.gauche[i], bras.droite[i]])) }
        }
        t += Trace.pleine(.souple(ferme: true, (180, 280), (175, 225), (190, 190), (205, 225), (212, 175), (228, 178), (232, 225), (252, 195), (262, 210), (252, 285))) + Trace.pleine(.rond(685, 612, 38, 34))
        t += Trace.pleine(.rond(500, 215, 165, 160))
        let visiere = Forme.souple(ferme: true, (375, 215), (400, 135), (500, 110), (600, 135), (625, 215), (600, 290), (500, 315), (400, 290))
        t += Trace.traits(visiere, .souple(ferme: true, (410, 200), (430, 150), (480, 130), (450, 165), (425, 215)), .souple((560, 285), (595, 255), (608, 205)))
        t += Trace.hachurer(.souple(ferme: true, (520, 308), (600, 290), (625, 215), (608, 150), (590, 230), (560, 280)), angle: 0.8, pas: 9)
        t += Trace.traits(.rectangle(430, 420, 140, 90), .rond(458, 448, 12, 12), .rond(500, 448, 12, 12), .rond(542, 448, 12, 12), .rectangle(448, 474, 104, 22), .souple((430, 500), (370, 540), (350, 480)), .trait((372, 545), (628, 545)))
        t += Trace.traits(.rond(850, 180, 62, 62), .ovale(850, 180, 118, 24, angle: -0.35)) + [Trace(forme: .ovale(850, 168, 56, 34, angle: -0.35), encre: .papier)]
        t += Trace.traits(arc(850, 180, 62, 62, 0.46, 0.98), .arrondi((800, 160), (830, 145), (865, 135), (893, 135)))
        return t + Trace.traits(etoile(110, 120, 26), etoile(80, 480, 20), etoile(880, 420, 22), etoile(660, 60, 16), etoile(250, 640, 18))
    }()

    static let rose: [Trace] = {
        let x0: CGFloat = 500, y0: CGFloat = 245
        var t = Trace.pleine(Tube(.souple((500, 380), (490, 480), (515, 600), (500, 735)), rayons: [11, 9, 9, 11]).contour)
        for f in [Forme.souple(ferme: true, (505, 610), (570, 530), (680, 500), (770, 520), (700, 595), (600, 630)), Forme.souple(ferme: true, (497, 540), (430, 480), (330, 470), (250, 505), (320, 565), (420, 580))] {
            t += Trace.pleine(f)
        }
        t += Trace.traits(.souple((505, 610), (620, 560), (770, 520)), .souple((497, 540), (380, 520), (250, 505)))
        for i in 0..<5 {
            let k: CGFloat = CGFloat(i) * 36
            t += Trace.fins(.trait((565 + k, 585 - k * 0.42), (590 + k, 545 - k * 0.28)), .trait((565 + k, 585 - k * 0.42), (610 + k * 0.9, 610 - k * 0.45)))
            t += Trace.fins(.trait((440 - k, 530 - k * 0.12), (420 - k * 0.95, 494 - k * 0.02)), .trait((440 - k, 530 - k * 0.12), (405 - k * 0.8, 562 - k * 0.1)))
        }
        t += Trace.traits(.trait((492, 460), (470, 445), (494, 442)), .trait((516, 660), (536, 642), (513, 640)))
        // Pétales, du plus grand au plus petit : chacun recouvre le précédent.
        let couronnes: [(Int, CGFloat, CGFloat, CGFloat)] = [(5, 95, 98, 0.3), (5, 66, 78, 0.95), (4, 40, 58, 0.2), (3, 20, 40, 0.9)]
        for (n, distance, taille, depart) in couronnes {
            for i in 0..<n {
                let a: CGFloat = depart + CGFloat(i) / CGFloat(n) * 2 * CGFloat.pi
                let c = polaire(x0, y0, distance, a)
                let petale = Forme.ovale(c.x, c.y, taille * 0.78, taille, angle: a)
                t += Trace.pleine(petale)
                let bord = Forme.ovale(c.x - 9 * cos(a), c.y - 9 * sin(a), taille * 0.74, taille * 0.93, angle: a).points
                t += Trace.fins(.ligne(Array(bord.prefix(9))), .ligne(Array(bord.suffix(9))))
                for j in -2...2 {
                    let b: CGFloat = a + CGFloat(j) * 0.16
                    t += Trace.fins(.ligne([polaire(x0, y0, distance + taille * 0.1, b), polaire(x0, y0, distance + taille * 0.38, b)]))
                }
            }
        }
        t += Trace.pleine(.rond(x0, y0, 30, 28))
        return t + Trace.traits(.ligne((0...60).map { (i: Int) -> CGPoint in
            polaire(x0, y0, 3 + CGFloat(i) * 0.42, CGFloat(i) / 60 * 4.5 * CGFloat.pi)
        }))
    }()

    static let immeubles: [Trace] = {
        let horizon: CGFloat = 470
        /// Façade fuyant vers `fuite`, avec ses fenêtres.
        func facade(_ x0: CGFloat, _ x1: CGFloat, _ haut: CGFloat, _ bas: CGFloat, fuite: CGFloat, colonnes: Int, etages: Int) -> [Trace] {
            func p(_ u: CGFloat, _ v: CGFloat) -> (CGFloat, CGFloat) {
                let x: CGFloat = x0 + (x1 - x0) * u
                let k: CGFloat = (x - fuite) / (x0 - fuite)
                let y: CGFloat = haut + (bas - haut) * v
                return (x, horizon + (y - horizon) * k)
            }
            var r = Trace.pleine(.trait(p(0, 0), p(1, 0), p(1, 1), p(0, 1), p(0, 0)))
            for c in 0..<colonnes {
                for e in 0..<etages {
                    let u0: CGFloat = (CGFloat(c) + 0.25) / CGFloat(colonnes), u1: CGFloat = (CGFloat(c) + 0.75) / CGFloat(colonnes)
                    let v0: CGFloat = 0.05 + (CGFloat(e) + 0.2) / CGFloat(etages) * 0.92, v1: CGFloat = 0.05 + (CGFloat(e) + 0.72) / CGFloat(etages) * 0.92
                    let f = Forme.trait(p(u0, v0), p(u1, v0), p(u1, v1), p(u0, v1), p(u0, v0))
                    r += Trace.traits(f)
                    if (c + e * 2) % 3 == 0 { r += Trace.hachurer(f, angle: 0.8, pas: 7) }
                }
            }
            return r
        }
        var t = Trace.traits(.trait((30, horizon), (970, horizon)))
        t += facade(250, 90, 260, 530, fuite: -500, colonnes: 3, etages: 5) + facade(250, 350, 260, 530, fuite: 1500, colonnes: 2, etages: 5)
        t += facade(740, 660, 210, 540, fuite: -500, colonnes: 2, etages: 7) + facade(740, 930, 210, 540, fuite: 1500, colonnes: 4, etages: 7)
        let ombree = facade(500, 330, 60, 630, fuite: -500, colonnes: 4, etages: 9)
        t += ombree + facade(500, 690, 60, 630, fuite: 1500, colonnes: 4, etages: 9)
        return t + Trace.traits(.trait((500, 690), (40, 600)), .trait((500, 690), (960, 600))) + Trace.fins(.trait((500, 725), (200, 672)), .trait((500, 725), (800, 672)))
    }()

    // MARK: Ados et adultes

    static let lion: [Trace] = {
        var t: [Trace] = []
        let rangs: [(CGFloat, CGFloat, Int)] = [(300, 62, 46), (250, 72, 40), (205, 70, 34)]
        for (r, l, n) in rangs {
            for i in 0..<n {
                let a: CGFloat = CGFloat(i) / CGFloat(n) * 2 * CGFloat.pi
                let alea: CGFloat = sin(CGFloat(i * 7) + r)
                let base1 = polaire(500, 380, r - 40, a - 0.09), base2 = polaire(500, 380, r - 40, a + 0.09)
                let pointe = polaire(500, 380, r + l * 0.55 + alea * 9, a + 0.13 + alea * 0.03)
                let c1 = polaire(500, 380, r + 8, a - 0.08), c2 = polaire(500, 380, r + 4, a + 0.13)
                t += Trace.pleine(.ligne(Forme.courbe(base1, c1, c1, pointe).points + Forme.courbe(pointe, c2, c2, base2).points))
                t += Trace.fins(.courbe(polaire(500, 380, r - 28, a), polaire(500, 380, r, a + 0.01), polaire(500, 380, r + 12, a + 0.05), polaire(500, 380, r + 24 + alea * 6, a + 0.09)))
            }
        }
        for o in [Forme.rond(335, 215, 52, 50), Forme.rond(665, 215, 52, 50)] { t += Trace.pleine(o) }
        t += paire(.arrondi((305, 235), (300, 195), (340, 180), (365, 200))) + Trace.hachurer(.rond(342, 222, 28, 24), angle: 1, pas: 8) + Trace.hachurer(.rond(658, 222, 28, 24), angle: 2.1, pas: 8)
        let face = Forme.souple(ferme: true, (500, 170), (610, 190), (675, 280), (680, 390), (640, 490), (590, 580), (500, 620), (410, 580), (360, 490), (320, 390), (325, 280), (390, 190))
        t += Trace.pleine(face)
        let oeil = Forme.souple(ferme: true, (375, 335), (405, 312), (445, 325), (458, 352), (415, 355))
        t += paire(oeil, .rond(418, 335, 15, 17), .souple((355, 320), (400, 285), (455, 300), (470, 340)), .souple((370, 350), (415, 372), (462, 362)),
                   .souple((468, 345), (455, 420), (440, 475)), .souple((500, 530), (470, 560), (420, 550), (395, 500), (430, 470)))
        t += [Trace(forme: .rond(418, 335, 7, 9), encre: .aplat(0.9)), Trace(forme: .rond(582, 335, 7, 9), encre: .aplat(0.9))]
        let nez = Forme.souple(ferme: true, (445, 462), (500, 450), (555, 462), (535, 495), (500, 512), (465, 495))
        t += Trace.pleine(nez) + Trace.gris(0.55, nez) + Trace.traits(.trait((500, 512), (500, 532)), .souple((440, 568), (500, 590), (560, 568)))
        var cote: [Trace] = []
        for i in 0..<9 {
            let k: CGFloat = CGFloat(i)
            cote += Trace.fins(.trait((492 - k * 7, 195 + k * 7), (488 - k * 6, 235 + k * 7)), .trait((345 + k * 5, 385 + k * 20), (362 + k * 6, 405 + k * 18)), .trait((476 - k * 1.5, 300 + k * 17), (470 - k * 1.8, 318 + k * 16)))
            if i < 4 {
                cote += Trace.traits(.rond(415 + k * 14, 512 + (k == 3 ? -6 : k * 6), 3, 3))
                cote += Trace.fins(.arrondi((412, 510 + k * 9), (350, 495 + k * 18), (290, 495 + k * 24), (225, 510 + k * 32)))
            }
        }
        t += cote + cote.map { Trace(forme: $0.forme.miroir, encre: $0.encre) }
        for i in 0..<9 {
            let x: CGFloat = 440 + CGFloat(i) * 15
            t += Trace.fins(.souple((x, 595), (x + (x - 500) * 0.08, 630), (x + (500 - x) * 0.25, 672)))
        }
        return t
    }()

    static let nautile: [Trace] = {
        let x0: CGFloat = 545, y0: CGFloat = 385
        // Spirale logarithmique : le rayon triple à chaque tour.
        func r(_ a: CGFloat) -> CGFloat { 330 * exp((a - 5.6 * CGFloat.pi) * 0.1749) }
        func p(_ a: CGFloat, _ k: CGFloat = 1) -> CGPoint { polaire(x0, y0, r(a) * k, a + 0.75) }
        let fin: CGFloat = 5.6 * CGFloat.pi
        var t = Trace.traits(.ligne((0...220).map { (i: Int) -> CGPoint in p(fin * CGFloat(i) / 220) }))
        var a: CGFloat = 2.1 * CGFloat.pi
        while a < fin - 1.35 {
            let dedans = p(a - 2 * CGFloat.pi), dehors = p(a)
            let creux1 = p(a - 0.34, 0.55), creux2 = p(a - 0.3, 0.85)
            let cloison = Forme.courbe(dedans, creux1, creux2, dehors)
            t += Trace.traits(cloison)
            let suivante = Forme.courbe(p(a + 0.07 - 2 * CGFloat.pi), p(a - 0.27, 0.55), p(a - 0.23, 0.85), p(a + 0.07))
            t += Trace.gris(0.3, .ligne(cloison.points + suivante.points.reversed()))
            t += Trace.fins(.ligne([p(a - 0.12, 0.97), p(a - 0.12, 0.86)]), .ligne([p(a - 0.17, 0.97), p(a - 0.17, 0.89)]))
            a += 0.235
        }
        // Ouverture et rayures de la grande chambre.
        t += Trace.traits(.courbe(p(fin), polaire(x0, y0, 250, fin + 0.95), polaire(x0, y0, 180, fin + 0.6), p(fin - 2 * CGFloat.pi)))
        for i in 0..<9 {
            let b: CGFloat = fin - 1.15 + CGFloat(i) * 0.125
            t += Trace.fins(.courbe(p(b, 0.98), p(b + 0.02, 0.85), p(b + 0.06, 0.7), p(b + 0.1, 0.52 + CGFloat(i % 3) * 0.06)))
        }
        return t
    }()

    static let main: [Trace] = {
        let contour = Forme.souple((405, 735), (395, 640), (370, 560), (300, 500), (225, 430), (185, 370), (205, 345), (250, 365), (320, 425), (375, 450), (385, 400), (372, 300), (360, 190), (368, 130), (395, 125), (412, 180), (430, 290), (448, 345),
                                   (458, 300), (455, 180), (460, 85), (485, 60), (508, 85), (510, 180), (512, 300), (522, 345), (538, 300), (550, 200), (568, 115), (595, 105), (610, 135), (600, 230), (588, 330), (592, 385), (618, 340), (652, 260), (685, 215), (708, 225), (705, 265), (672, 360), (645, 460), (625, 560), (600, 640), (600, 735))
        var t = Trace.traits(contour)
        t += Trace.traits(.souple((385, 455), (440, 500), (455, 580), (425, 665)), .souple((620, 455), (550, 470), (470, 455), (420, 425)), .souple((400, 470), (480, 500), (560, 555), (590, 610)), .souple((490, 640), (505, 560), (500, 480)))
        let plis: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(383, 255, 417, 248), (392, 345, 438, 338), (457, 165, 509, 165), (456, 262, 512, 262), (546, 205, 604, 215), (538, 295, 594, 305), (655, 275, 698, 295), (628, 345, 674, 362), (255, 368, 238, 405), (318, 425, 296, 462)]
        for (a, b, c, d) in plis {
            t += Trace.fins(.trait((a + 4, b), (c - 4, d)), .trait((a + 8, b + 7), (c - 8, d + 7)))
        }
        t += Trace.traits(.arrondi((410, 700), (460, 712), (540, 712), (598, 700))) + Trace.fins(.arrondi((410, 715), (460, 726), (540, 726), (598, 715)))
        t += Trace.hachurer(.souple(ferme: true, (598, 720), (600, 640), (625, 560), (648, 455), (600, 470), (575, 560), (560, 640), (560, 720)), angle: 2.2, pas: 10)
        t += Trace.hachurer(.souple(ferme: true, (378, 460), (430, 505), (445, 580), (418, 660), (400, 640), (415, 580), (400, 520)), angle: 2.2, pas: 10)
        t += Trace.hachurer(.souple(ferme: true, (508, 90), (510, 180), (512, 300), (520, 340), (498, 300), (496, 180)), angle: 2.2, pas: 9)
        t += Trace.hachurer(.souple(ferme: true, (409, 180), (430, 290), (446, 342), (420, 300), (400, 200)), angle: 2.2, pas: 9)
        return t + Trace.hachurer(.souple(ferme: true, (606, 140), (600, 230), (588, 330), (578, 330), (586, 230)), angle: 2.2, pas: 9)
            + Trace.hachurer(.souple(ferme: true, (703, 260), (672, 360), (645, 455), (635, 440), (660, 350)), angle: 2.2, pas: 9)
    }()

    static let crane: [Trace] = {
        let voute = Forme.souple(ferme: true, (500, 60), (630, 85), (715, 180), (730, 300), (700, 385), (690, 450), (635, 480), (610, 540), (500, 560), (390, 540), (365, 480), (310, 450), (300, 385), (270, 300), (285, 180), (370, 85))
        let machoire = Forme.souple(ferme: true, (345, 470), (365, 600), (420, 690), (500, 710), (580, 690), (635, 600), (655, 470), (600, 560), (500, 590), (400, 560))
        var t = Trace.pleine(machoire) + Trace.pleine(voute)
        let orbite = Forme.souple(ferme: true, (345, 330), (390, 290), (450, 300), (470, 350), (440, 405), (380, 410), (345, 375))
        for (o, a) in [(orbite, CGFloat(0.8)), (orbite.miroir, CGFloat(2.3))] {
            t += Trace.gris(0.45, o) + Trace.traits(o) + Trace.hachurer(o, angle: a, pas: 9) + Trace.hachurer(o, angle: a + 1.1, pas: 13)
        }
        let nez = Forme.souple(ferme: true, (500, 395), (522, 430), (535, 470), (510, 478), (500, 465), (490, 478), (465, 470), (478, 430))
        t += Trace.gris(0.6, nez) + Trace.traits(nez) + Trace.hachurer(nez, angle: 0.8, pas: 8)
        t += Trace.traits(.souple((395, 545), (450, 572), (500, 578), (550, 572), (605, 545)))
        for i in 0..<8 {
            let x: CGFloat = 408 + CGFloat(i) * 23
            let d: CGFloat = (x + 11 - 500) / 100
            let y: CGFloat = 512 - d * d * 10
            t += Trace.pleine(.souple(ferme: true, (x, y), (x + 11, y - 6), (x + 22, y), (x + 20, y + 40), (x + 11, y + 46), (x + 3, y + 40)))
            t += Trace.pleine(.souple(ferme: true, (x + 2, y + 52), (x + 11, y + 48), (x + 20, y + 52), (x + 21, y + 88), (x + 11, y + 94), (x + 1, y + 88)))
        }
        t += paire(.souple((330, 300), (380, 262), (450, 272), (480, 310)), .souple((315, 440), (365, 430), (420, 440), (440, 480)), .souple((300, 290), (318, 330), (312, 380)), .souple((290, 200), (330, 240), (325, 290)))
        let tempe = Forme.souple(ferme: true, (275, 300), (300, 385), (315, 445), (330, 400), (318, 330), (300, 260))
        let joue = Forme.souple(ferme: true, (372, 485), (400, 480), (402, 540), (425, 600), (440, 680), (385, 620))
        for z in [tempe, joue] { t += Trace.hachurer(z, angle: 0.8, pas: 9) + Trace.hachurer(z.miroir, angle: 2.3, pas: 9) }
        t += Trace.hachurer(.souple(ferme: true, (630, 88), (715, 180), (728, 300), (690, 280), (680, 190)), angle: 2.3, pas: 11)
        return t + Trace.fins(.trait((540, 62), (548, 95), (535, 118), (556, 145), (548, 180)), .trait((535, 118), (512, 132)))
    }()

    static let tournesol: [Trace] = {
        let x0: CGFloat = 500, y0: CGFloat = 270
        var t = Trace.pleine(Tube(.souple((500, 400), (512, 520), (498, 640), (505, 738)), rayons: [15, 13, 13, 15]).contour)
        for f in [Forme.souple(ferme: true, (510, 620), (580, 540), (700, 520), (800, 570), (710, 650), (600, 665)), Forme.souple(ferme: true, (500, 660), (430, 570), (310, 545), (215, 590), (300, 680), (410, 700))] { t += Trace.pleine(f) }
        t += Trace.traits(.souple((510, 620), (640, 590), (800, 570)), .souple((500, 660), (370, 620), (215, 590)))
        for i in 0..<5 {
            let k: CGFloat = CGFloat(i) * 38
            t += Trace.fins(.souple((570 + k, 607 - k * 0.12), (605 + k, 580 - k * 0.1), (630 + k * 0.9, 548 + k * 0.02)), .souple((570 + k, 607 - k * 0.12), (610 + k, 620 - k * 0.1), (640 + k * 0.8, 648 - k * 0.12)))
            t += Trace.fins(.souple((440 - k, 640 - k * 0.24), (405 - k, 605 - k * 0.16), (385 - k * 0.85, 575 - k * 0.02)), .souple((440 - k, 640 - k * 0.24), (400 - k, 655 - k * 0.2), (375 - k * 0.8, 688 - k * 0.2)))
        }
        for (n, r, depart) in [(21, CGFloat(185), CGFloat(0)), (21, CGFloat(172), CGFloat(0.15))] {
            for i in 0..<n {
                let a: CGFloat = depart + CGFloat(i) / CGFloat(n) * 2 * CGFloat.pi
                let pointe = polaire(x0, y0, r + 55 + 10 * sin(CGFloat(i * 5)), a)
                let g1 = polaire(x0, y0, 110, a - 0.12), g2 = polaire(x0, y0, 110, a + 0.12)
                let c1 = polaire(x0, y0, r + 5, a - 0.2), c2 = polaire(x0, y0, r + 5, a + 0.2)
                t += Trace.pleine(.ligne(Forme.courbe(g1, c1, c1, pointe).points + Forme.courbe(pointe, c2, c2, g2).points))
                t += Trace.fins(.ligne([polaire(x0, y0, 125, a - 0.03), polaire(x0, y0, r + 15, a - 0.02)]), .ligne([polaire(x0, y0, 125, a + 0.04), polaire(x0, y0, r + 5, a + 0.03)]))
            }
        }
        t += Trace.pleine(.rond(x0, y0, 124, 124))
        // Graines placées selon l'angle d'or, comme dans la vraie fleur.
        for i in 1..<230 {
            let k: CGFloat = CGFloat(i)
            let r: CGFloat = 7.9 * k.squareRoot()
            let p = polaire(x0, y0, r, k * 2.399963)
            let taille: CGFloat = 2.2 + r * 0.022
            t += Trace.fins(.ovale(p.x, p.y, taille * 1.4, taille, angle: k * 2.399963))
        }
        return t + Trace.gris(0.22, .rond(x0, y0, 55, 55))
    }()

    static let verre: [Trace] = {
        let gauche = Forme.souple((372, 95), (345, 200), (350, 300), (400, 390), (480, 432), (489, 470), (491, 570), (482, 640), (430, 672), (365, 690))
        let vin = Forme.ligne(Forme.souple((347, 235), (350, 300), (400, 390), (480, 432)).points + Forme.souple((520, 432), (600, 390), (650, 300), (653, 235)).points + arc(500, 235, 153, 30, 0, 0.5).points)
        var t = Trace.gris(0.16, .ovale(600, 706, 290, 20, angle: 0.02)) + Trace.traits(.trait((60, 560), (340, 560)), .trait((660, 560), (940, 560)))
        t += Trace.gris(0.42, vin) + [Trace(forme: .rond(500, 235, 153, 30), encre: .papier)] + Trace.gris(0.25, .rond(500, 235, 153, 30))
        t += Trace.traits(gauche, gauche.miroir, .rond(500, 95, 128, 24), .rond(500, 95, 121, 19), .rond(500, 235, 153, 30), arc(500, 690, 135, 26, -0.02, 0.52), .arrondi((365, 690), (400, 668), (450, 664), (482, 660)), .arrondi((635, 690), (600, 668), (550, 664), (518, 660)))
        t += Trace.hachurer(.souple(ferme: true, (640, 260), (645, 310), (595, 388), (525, 428), (560, 380), (610, 310)), angle: 2.2, pas: 8)
        t += Trace.hachurer(.souple(ferme: true, (505, 440), (512, 470), (510, 570), (520, 650), (505, 650), (502, 560)), angle: 0.4, pas: 9)
        let reflet = Forme.souple(ferme: true, (375, 265), (392, 262), (398, 310), (425, 360), (408, 358), (380, 312))
        t += [Trace(forme: reflet, encre: .papier)] + Trace.fins(reflet)
        t += Trace.fins(.souple((388, 125), (372, 190), (374, 212)), .souple((402, 128), (390, 180), (390, 208)), .souple((622, 130), (636, 190), (634, 210)))
        let citron = Forme.rond(800, 640, 92, 74)
        t += Trace.gris(0.3, .rond(830, 708, 105, 14)) + Trace.pleine(citron) + Trace.pleine(.souple(ferme: true, (884, 620), (912, 632), (912, 652), (884, 662)))
        for i in 0..<8 { t += Trace.gris(0.06, .ombreBoule(CGPoint(x: 800, y: 640), rayon: 73, angle: 0.9, bord: -0.2 + CGFloat(i) * 0.13)) }
        for i in 0..<34 {
            let p = polaire(0, 0, 11 * CGFloat(i + 1).squareRoot(), CGFloat(i) * 2.4)
            t += Trace.fins(.rond(800 + p.x * 1.15, 640 + p.y * 0.9, 1.6, 1.6))
        }
        return t
    }()

    static let rosace: [Trace] = {
        let x0: CGFloat = 500, y0: CGFloat = 375
        var t = Trace.traits(.rond(x0, y0, 350, 350), .rond(x0, y0, 332, 332), .rond(x0, y0, 312, 312), .rond(x0, y0, 92, 92), .rond(x0, y0, 80, 80), .rond(x0, y0, 26, 26))
        for i in 0..<48 {
            let p = polaire(x0, y0, 341, CGFloat(i) / 48 * 2 * CGFloat.pi)
            t += Trace.fins(.rond(p.x, p.y, 6, 6))
        }
        for i in 0..<8 {
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 4
            let p = polaire(x0, y0, 52, a)
            t += Trace.traits(.ovale(p.x, p.y, 22, 13, angle: a))
        }
        for i in 0..<12 {
            let a: CGFloat = CGFloat(i) * CGFloat.pi / 6, m: CGFloat = a + CGFloat.pi / 12
            // Lancette : deux côtés droits fermés par un arc brisé.
            for (retrait, encre) in [(CGFloat(0), Encre.trait), (CGFloat(8), Encre.hachure)] {
                let b0: CGFloat = 0.21 - retrait / 130, b1: CGFloat = 0.215 - retrait / 230
                let pied1 = polaire(x0, y0, 97 + retrait, a - b0), pied2 = polaire(x0, y0, 97 + retrait, a + b0)
                let epaule1 = polaire(x0, y0, 205, a - b1), epaule2 = polaire(x0, y0, 205, a + b1)
                let pointe = polaire(x0, y0, 262 - retrait * 1.4, a)
                let c1 = polaire(x0, y0, 240 - retrait, a - b1 * 0.85), c2 = polaire(x0, y0, 240 - retrait, a + b1 * 0.85)
                t.append(Trace(forme: .ligne([pied1] + Forme.courbe(epaule1, c1, c1, pointe).points + Forme.courbe(pointe, c2, c2, epaule2).points + [pied2, pied1]), encre: encre))
            }
            let trefle = polaire(x0, y0, 212, a)
            for j in 0..<3 {
                let q = polaire(trefle.x, trefle.y, 11, a + CGFloat(j) * 2 * CGFloat.pi / 3)
                t += Trace.traits(.rond(q.x, q.y, 10, 10))
            }
            t += Trace.fins(.ligne([polaire(x0, y0, 108, a), polaire(x0, y0, 188, a)]))
            let rond = polaire(x0, y0, 272, m)
            t += Trace.traits(.rond(rond.x, rond.y, 37, 37), .rond(rond.x, rond.y, 30, 30))
            for j in 0..<4 {
                let q = polaire(rond.x, rond.y, 12, m + CGFloat(j) * CGFloat.pi / 2)
                t += Trace.traits(.rond(q.x, q.y, 11, 11))
            }
        }
        return t
    }()
}

import Foundation

/// Modèles contemporains : compositions originales.
enum Contemporain {
    typealias P = (CGFloat, CGFloat)

    // MARK: 3-5 ans

    static let cailloux: [Trace] = {
        var t = Trace.traits(.souple((180, 700), (400, 690), (620, 698), (820, 690)))
        t += Trace.pleine(.souple(ferme: true, (270, 620), (400, 555), (620, 560), (740, 630), (640, 695), (380, 698)))
        t += Trace.pleine(.souple(ferme: true, (330, 500), (450, 440), (600, 450), (670, 510), (590, 565), (410, 565)))
        t += Trace.pleine(.souple(ferme: true, (390, 380), (480, 330), (600, 345), (630, 400), (560, 450), (430, 447)))
        t += Trace.pleine(.souple(ferme: true, (430, 270), (510, 225), (580, 260), (580, 315), (500, 342), (440, 325))) + Trace.pleine(.rond(505, 165, 50, 58))
        for (x, y) in [(350, 625), (430, 600), (510, 630), (590, 600), (660, 635), (430, 660), (580, 660)] as [P] { t += Trace.traits(.rond(x, y, 14, 14)) }
        for x in stride(from: CGFloat(400), through: 610, by: 42) { t += Trace.traits(.trait((x, 458), (x, 555))) }
        t += Trace.traits(.vague(412, 392, longueur: 200, hauteur: 16, bosses: 3)) + Trace.gris(0.7, .souple(ferme: true, (430, 270), (510, 225), (580, 260), (580, 315), (500, 342), (440, 325)))
        return t
    }()

    static let mobile: [Trace] = {
        var t = Trace.traits(.trait((500, 30), (500, 130)), .souple((230, 175), (500, 130), (790, 190)), .trait((230, 175), (230, 260)), .souple((120, 285), (230, 260), (350, 290)), .trait((120, 285), (120, 400)), .trait((350, 290), (350, 420)), .trait((790, 190), (790, 290)), .souple((660, 325), (790, 290), (900, 330)), .trait((660, 325), (660, 470)), .trait((900, 330), (900, 420)), .trait((500, 130), (500, 480)))
        t += Trace.pleine(.rond(120, 455, 55, 55)) + Trace.gris(0.7, .rond(120, 455, 55, 55)) + Trace.pleine(.trait((350, 420), (420, 560), (280, 560), (350, 420)))
        t += Trace.pleine(.souple(ferme: true, (500, 480), (570, 530), (550, 640), (470, 660), (430, 560))) + [Trace(forme: .souple(ferme: true, (500, 480), (570, 530), (550, 640), (470, 660), (430, 560)), encre: .aplatAccent)]
        return t + Trace.pleine(.rectangle(610, 470, 100, 100)) + Trace.traits(.trait((610, 470), (710, 570))) + Trace.pleine(.souple(ferme: true, (900, 420), (950, 490), (900, 560), (850, 490)))
    }()

    // MARK: 6-8 ans

    static let graffiti: [Trace] = {
        // « WOW » en lettres gonflées, avec leur épaisseur.
        func w(_ x: CGFloat, _ y: CGFloat, _ k: CGFloat) -> [Forme] {
            let p: [P] = [(0, 0), (45, 230), (105, 75), (165, 230), (215, 0)]
            return (0..<4).map { i in
                let a = p[i], b = p[i + 1]
                return Tube(.souple((x + a.0 * k, y + a.1), (x + (a.0 + b.0) / 2 * k, y + (a.1 + b.1) / 2), (x + b.0 * k, y + b.1)), rayons: [44, 46, 44]).contour
            } + p.map { Forme.rond(x + $0.0 * k, y + $0.1, 44, 44) }
        }
        let lettres: [[Forme]] = [w(115, 270, 1), [.rond(500, 385, 135, 160)], w(670, 250, 1)]
        var t: [Trace] = []
        for f in lettres { for k in stride(from: CGFloat(30), to: 0, by: -6) { t += f.map { Trace(forme: .ligne($0.points.map { CGPoint(x: $0.x + k, y: $0.y + k) }), encre: .contour) } } }
        for f in lettres { t += f.map { Trace(forme: $0, encre: .contour) } + f.map { Trace(forme: $0, encre: .papier) } }
        t += Trace.traits(.rond(500, 385, 45, 68))
        // Reflets, coulures, étoiles.
        for (x, y) in [(95, 265), (395, 330), (652, 245)] as [P] { t += Trace.traits(.souple((x, y + 45), (x - 2, y + 15), (x + 12, y - 8))) }
        for (x, l) in [(175, 60), (478, 50), (735, 75), (850, 45)] as [P] { let y: CGFloat = x < 300 ? 565 : x < 600 ? 560 : 545; t += Trace.traits(.souple((x - 9, y), (x - 9, y + l), (x, y + l + 12), (x + 9, y + l), (x + 9, y))) }
        for (x, y, r) in [(330, 130, 45), (620, 120, 32), (930, 640, 40), (70, 640, 34)] as [(CGFloat, CGFloat, CGFloat)] { t += Trace.pleine(Galerie.etoile(x, y, r)) }
        return t
    }()

    static let chatMotifs: [Trace] = {
        let queue = Tube(.souple((640, 640), (790, 650), (840, 540), (780, 420), (830, 330)), rayons: [32, 34, 32, 28, 16]).contour
        let corps = Forme.souple(ferme: true, (430, 330), (570, 330), (640, 430), (690, 600), (660, 710), (340, 710), (310, 600), (360, 430))
        let tete = Forme.ligne(Forme.souple((340, 200), (335, 60)).points + Forme.souple((335, 60), (430, 110), (500, 102), (570, 110), (665, 60)).points + Forme.souple((665, 60), (672, 220), (640, 310), (560, 365), (500, 375), (440, 365), (360, 310), (328, 220), (340, 200)).points)
        var t = Trace.pleine(queue), formes = [corps, tete]
        func dans(_ f: Forme, _ z: @escaping (CGPoint) -> Bool) -> (CGPoint) -> Bool { { Galerie.interieur(f, $0) && z($0) } }
        t += Trace.hachures(angle: 0.15, pas: 24, dans: { Galerie.interieur(queue, $0) })
        t += Trace.pleine(corps)
        // Trois zones, trois motifs.
        t += Trace.hachures(angle: 1.57, pas: 20, dans: dans(corps) { $0.y > 385 && $0.y < 480 })
        t += Trace.traits(.souple((345, 482), (430, 500), (570, 470), (656, 484)), .souple((312, 590), (430, 570), (570, 605), (686, 590)))
        for i in 0..<8 { for j in 0..<2 { let x: CGFloat = 350 + CGFloat(i) * 42 + CGFloat(j) * 20, y: CGFloat = 515 + CGFloat(j) * 38; if Galerie.interieur(corps, CGPoint(x: x + 14, y: y)) && Galerie.interieur(corps, CGPoint(x: x - 14, y: y)) { t += Trace.gris(0.85, .rond(x, y, 10, 10)) } } }
        for j in 0..<3 { for i in 0..<8 { let x: CGFloat = 330 + CGFloat(i) * 46 + CGFloat(j % 2) * 23, y: CGFloat = 625 + CGFloat(j) * 27; if x > 340 && x < 650 { t += Trace.traits(Galerie.arc(x, y, 23, 20, 0, 0.5)) } } }
        t += Trace.pleine(tete); formes.removeAll()
        t += Trace.traits(.souple((400, 118), (420, 170), (500, 190), (580, 170), (600, 118))) + Trace.hachures(angle: 1.57, pas: 17, dans: { Galerie.interieur(tete, $0) && $0.y < 168 && abs($0.x - 500) < 78 })
        for s in [CGFloat(-1), 1] {
            t += Trace.pleine(.souple(ferme: true, (500 + s * 35, 250), (500 + s * 75, 215), (500 + s * 118, 228), (500 + s * 85, 262))) + Trace.gris(0.95, .rond(500 + s * 76, 238, 9, 21))
            t += Trace.traits(.trait((500 + s * 345 / 2.4, 285), (500 + s * 250, 270)), .trait((500 + s * 140, 302), (500 + s * 250, 312)), .trait((500 + s * 155, 90), (500 + s * 140, 150), (500 + s * 108, 122)))
        }
        return t + Trace.gris(0.95, .trait((482, 285), (518, 285), (500, 303), (482, 285))) + Trace.traits(.souple((455, 325), (480, 335), (500, 303), (520, 335), (545, 325)))
    }()

    static let vaseFeuilles: [Trace] = {
        // Taches décalées derrière un trait fin.
        var t = [Trace(forme: .souple(ferme: true, (250, 180), (450, 90), (620, 190), (560, 370), (340, 400)), encre: .aplatAccent)] + Trace.gris(0.15, .souple(ferme: true, (520, 330), (760, 280), (830, 470), (690, 600), (500, 520)))
        func feuille(_ a: P, _ b: P, _ l: CGFloat) -> [Trace] {
            let dx: CGFloat = b.0 - a.0, dy: CGFloat = b.1 - a.1, n: CGFloat = hypot(dx, dy)
            func p(_ u: CGFloat, _ v: CGFloat) -> P { (a.0 + dx * u - dy / n * v, a.1 + dy * u + dx / n * v) }
            var r = Trace.traits(.souple(ferme: true, a, p(0.3, l), p(0.7, l * 0.75), b, p(0.7, -l * 0.75), p(0.3, -l)), .trait(a, p(0.9, 0)))
            for i in 1..<5 { let u: CGFloat = CGFloat(i) * 0.17; r += Trace.fins(.trait(p(u, 0), p(u + 0.13, l * 0.75)), .trait(p(u, 0), p(u + 0.13, -l * 0.75))) }
            return r
        }
        t += Trace.traits(.souple((490, 480), (470, 350), (400, 250)), .souple((505, 480), (520, 330), (510, 210)), .souple((520, 480), (570, 370), (670, 300)), .souple((495, 400), (400, 390), (330, 400)), .souple((520, 420), (620, 420), (700, 450)))
        t += feuille((400, 250), (270, 90), 50) + feuille((510, 210), (560, 35), 48) + feuille((670, 300), (820, 170), 48) + feuille((330, 400), (170, 340), 42) + feuille((700, 450), (850, 470), 38)
        let vase = Forme.souple(ferme: true, (455, 470), (555, 470), (545, 520), (620, 600), (590, 700), (420, 700), (390, 600), (465, 520))
        t += Trace.pleine(vase) + Trace.hachures(angle: 1.57, pas: 14, dans: { Galerie.interieur(vase, $0) && $0.y > 610 }) + Trace.traits(.souple((392, 606), (505, 622), (618, 606)))
        return t + Trace.traits(.trait((150, 706), (860, 706)))
    }()

    // MARK: 9-12 ans

    static let uneLigne: [Trace] = Trace.traits(.souple(
        (60, 690), (190, 660), (290, 610), (335, 530), (330, 440), (290, 350), (285, 240), (340, 130), (450, 75), (570, 85), (650, 150), (640, 215), (560, 190), (480, 150), (400, 190), (385, 270), (420, 285),
        (460, 262), (500, 270), (520, 292), (490, 308), (450, 304), (425, 290), (455, 272), (478, 290), (470, 302), (455, 290), (480, 250), (540, 240), (575, 262), (585, 310), (610, 365), (590, 388), (560, 380), (572, 402),
        (580, 430), (612, 442), (585, 455), (545, 455), (590, 462), (606, 478), (580, 494), (572, 515), (585, 545), (560, 580), (500, 578), (440, 545), (420, 580), (450, 640), (540, 665), (640, 640), (700, 560), (690, 460), (730, 380), (790, 340), (850, 370), (850, 430), (800, 450), (770, 410), (800, 360), (870, 330), (920, 370), (900, 450), (830, 490), (770, 480), (745, 560), (780, 640), (860, 670), (945, 660)))

    static let renard: [Trace] = {
        var t: [Trace] = []
        // Facettes : trois points et une valeur, moitié droite.
        let f: [([P], CGFloat)] = [
            ([(0, 170), (90, 190), (0, 330)], 0.12), ([(90, 190), (150, 330), (0, 330)], 0.3), ([(0, 330), (70, 330), (0, 480)], 0.2), ([(70, 330), (150, 330), (110, 450)], 0.45),
            ([(70, 330), (110, 450), (45, 530)], 0.08), ([(70, 330), (45, 530), (0, 480)], 0.34), ([(0, 480), (45, 530), (0, 640)], 0.55), ([(45, 530), (40, 620), (0, 640)], 0.25), ([(0, 640), (40, 620), (30, 670), (0, 690)], 0.95),
            ([(90, 190), (130, 40), (175, 200)], 0.5), ([(130, 40), (230, 20), (175, 200)], 0.75), ([(230, 20), (270, 230), (175, 200)], 0.35), ([(90, 190), (175, 200), (150, 330)], 0.18), ([(175, 200), (270, 230), (260, 340), (150, 330)], 0.4),
            ([(150, 330), (260, 340), (320, 430), (200, 440)], 0.1), ([(150, 330), (200, 440), (110, 450)], 0.28), ([(260, 340), (270, 230), (320, 430)], 0.55), ([(110, 450), (200, 440), (130, 560)], 0), ([(200, 440), (320, 430), (230, 540)], 0.06), ([(200, 440), (230, 540), (130, 560)], 0.16),
            ([(110, 450), (130, 560), (45, 530)], 0.14), ([(45, 530), (130, 560), (40, 620)], 0.05)]
        for s in [CGFloat(1), -1] {
            for (p, v) in f {
                let forme = Forme.ligne((p + [p[0]]).map { CGPoint(x: 500 + s * $0.0, y: $0.1) })
                t += Trace.pleine(forme)
                let valeur: CGFloat = min(0.95, v + (s > 0 ? 0.1 : 0))
                if v > 0 { t += Trace.gris(valeur, forme) }
            }
            let o = Forme.ligne([(78, 385), (132, 352), (122, 395), (78, 385)].map { CGPoint(x: 500 + s * $0.0, y: $0.1) })
            t += [Trace(forme: o, encre: .papier)] + Trace.gris(0.95, o) + [Trace(forme: .rond(500 + s * 110, 375, 6, 6), encre: .papier)]
        }
        return t
    }()

    /// Déplace un point comme si une boule gonflait la page.
    static func gonfler(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        let dx: CGFloat = x - 500, dy: CGFloat = y - 375, d: CGFloat = hypot(dx, dy), r: CGFloat = 270
        if d >= r || d < 0.01 { return CGPoint(x: x, y: y) }
        let n: CGFloat = r * sin(d / r * CGFloat.pi / 2)
        return CGPoint(x: 500 + dx * n / d, y: 375 + dy * n / d)
    }
    static let damier: [Trace] = {
        var t: [Trace] = []
        let c: CGFloat = 55
        for i in 0..<14 { for j in 0..<12 where (i + j) % 2 == 0 {
            let x: CGFloat = 115 + CGFloat(i) * c, y: CGFloat = 45 + CGFloat(j) * c
            var p: [CGPoint] = []
            for (a, b) in [((0, 0), (1, 0)), ((1, 0), (1, 1)), ((1, 1), (0, 1)), ((0, 1), (0, 0))] as [(P, P)] { for k in 0..<10 { let u: CGFloat = CGFloat(k) / 10; p.append(gonfler(x + (a.0 + (b.0 - a.0) * u) * c, y + (a.1 + (b.1 - a.1) * u) * c)) } }
            t += Trace.gris(0.92, .ligne(p + [p[0]]))
        } }
        return t + Trace.traits(.rectangle(115, 45, 770, 660))
    }()

    // MARK: Ados et adultes

    static let relief: [Trace] = {
        // Des lignes parallèles, plus épaisses là où le visage est dans l'ombre.
        func b(_ x: CGFloat, _ y: CGFloat, _ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> CGFloat { let u: CGFloat = (x - cx) / rx, v: CGFloat = (y - cy) / ry; return exp(-(u * u + v * v)) }
        func dedans(_ x: CGFloat, _ y: CGFloat) -> Bool {
            let dy: CGFloat = y - 340, l: CGFloat = dy < 0 ? 190 * (1 - pow(-dy / 285, 2.3)).squareRoot() : 190 * pow(max(0, 1 - pow(dy / 330, 2.6)), 0.62)
            return dy > -285 && dy < 330 && abs(x - 500) < l
        }
        func h(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
            let e: CGFloat = pow(abs(x - 500) / 215, 2.4) + pow(abs(y - 350) / 350, 2.4)
            var z: CGFloat = 150 * pow(max(0.001, 1 - e), 0.5)
            z += 62 * b(x, y, 500, 432, 30, 30) + 40 * b(x, y, 500, 380, 19, 70)
            for s in [CGFloat(-1), 1] {
                z += 17 * b(x, y, 500 + s * 27, 445, 17, 15) - 40 * b(x, y, 500 + s * 80, 340, 48, 27) + 25 * b(x, y, 500 + s * 82, 343, 33, 17)
                z += 15 * b(x, y, 500 + s * 80, 296, 62, 16) + 22 * b(x, y, 500 + s * 112, 420, 55, 45)
            }
            z += 17 * b(x, y, 500, 506, 48, 11) + 20 * b(x, y, 500, 536, 40, 14) - 13 * b(x, y, 500, 520, 58, 5) - 12 * b(x, y, 500, 565, 40, 11)
            return z + 24 * b(x, y, 500, 605, 42, 30)
        }
        func ombre(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
            guard dedans(x, y) else { return 0.12 }
            let gx: CGFloat = (h(x + 2, y) - h(x - 2, y)) / 8, gy: CGFloat = (h(x, y + 2) - h(x, y - 2)) / 8, n: CGFloat = (gx * gx + gy * gy + 1).squareRoot()
            var v: CGFloat = 0.92 - (gx * 0.58 + gy * 0.45 + 0.68) / n
            for s in [CGFloat(-1), 1] {
                // Sourcils, paupières et iris renforcés.
                let cx: CGFloat = 500 + s * 80
                v += 0.55 * b(x, y, cx + s * 4, 290 + abs(x - cx) * 0.12, 52, 8) + 0.6 * b(x, y, cx, 331 + pow((x - cx) / 40, 2) * 11, 42, 5) + 0.75 * b(x, y, cx, 345, 13, 12) + 0.35 * b(x, y, 500 + s * 17, 456, 10, 6)
            }
            v += 0.6 * b(x, y, 500, 519, 52, 4) + 0.2 * b(x, y, 500, 507, 42, 8)
            return min(1, max(0.08, v))
        }
        var t: [Trace] = []
        for i in 0..<70 {
            let y: CGFloat = 42 + CGFloat(i) * 9.6
            var haut: [CGPoint] = [], bas: [CGPoint] = []
            for j in 0...210 {
                let x: CGFloat = 185 + CGFloat(j) * 3, e: CGFloat = 0.5 + 3.9 * ombre(x, y)
                haut.append(CGPoint(x: x, y: y - e)); bas.append(CGPoint(x: x, y: y + e))
            }
            t += Trace.gris(0.95, .ligne(DessinsCours.alleger(haut) + DessinsCours.alleger(bas).reversed()))
        }
        return t
    }()

    static let tour: [Trace] = {
        var t: [Trace] = []
        // Ville basse, puis la tour dont chaque étage tourne un peu.
        for (x, y, l, g) in [(60, 560, 90, 0.2), (140, 500, 80, 0.35), (230, 590, 100, 0.12), (650, 540, 90, 0.3), (735, 480, 85, 0.15), (820, 570, 110, 0.4)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            t += Trace.pleine(.rectangle(x, y, l, 700 - y)) + Trace.gris(g, .rectangle(x, y, l, 700 - y))
            for k in stride(from: y + 16, to: 690, by: 18) { t += Trace.fins(.trait((x + 8, k), (x + l - 8, k))) }
        }
        let n = 34
        func coin(_ i: Int, _ c: Int) -> CGPoint {
            let k: CGFloat = CGFloat(i) / CGFloat(n)
            let a: CGFloat = 0.35 + k * 1.75 + CGFloat(c) * CGFloat.pi / 2, r: CGFloat = 150 - 62 * k + 14 * sin(k * 5)
            return CGPoint(x: 480 + r * cos(a), y: 675 - k * 590 + r * sin(a) * (0.12 + 0.12 * k) * -1)
        }
        for i in 0..<n {
            for c in 0..<4 {
                let a = coin(i, c), b = coin(i, (c + 1) % 4), d = coin(i + 1, (c + 1) % 4), e = coin(i + 1, c)
                // Seules les façades tournées vers nous sont dessinées.
                guard a.x > b.x else { continue }
                let f = Forme.ligne([a, b, d, e, a])
                let pente: CGFloat = (b.y - a.y) / max(1, a.x - b.x)
                t += Trace.pleine(f).prefix(1) + Trace.gris(min(0.85, max(0.05, 0.36 + pente * 1.5)), f) + Trace.fins(.ligne([a, b]))
            }
        }
        for c in 0..<4 { for i in 0..<n { let a = coin(i, c), b = coin(i + 1, c), av = coin(i, (c + 1) % 4), ap = coin(i, (c + 3) % 4); if a.x > av.x || ap.x > a.x { t += Trace.traits(.ligne([a, b])) } } }
        t += Trace.pleine(.ligne((0...4).map { coin(n, $0 % 4) }))
        return t + Trace.traits(.trait((30, 700), (970, 700)))
    }()

    static let escaliers: [Trace] = {
        var t: [Trace] = []
        // Dessin isométrique : x vers la droite, y vers la gauche, z vers le haut.
        let u: CGFloat = 40
        func p(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGPoint { CGPoint(x: 500 + (x - y) * u * 0.866, y: 600 + (x + y) * u * 0.5 - z * u) }
        func boite(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ l: CGFloat, _ m: CGFloat, _ h: CGFloat) {
            let haut = Forme.ligne([p(x, y, z + h), p(x + l, y, z + h), p(x + l, y + m, z + h), p(x, y + m, z + h), p(x, y, z + h)])
            let gauche = Forme.ligne([p(x, y + m, z + h), p(x + l, y + m, z + h), p(x + l, y + m, z), p(x, y + m, z), p(x, y + m, z + h)])
            let droite = Forme.ligne([p(x + l, y, z + h), p(x + l, y + m, z + h), p(x + l, y + m, z), p(x + l, y, z), p(x + l, y, z + h)])
            t += Trace.pleine(haut) + Trace.pleine(gauche) + Trace.gris(0.28, gauche) + Trace.pleine(droite) + Trace.gris(0.72, droite)
        }
        func arche(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, gauche: Bool) {
            let q: [CGPoint] = [(0, 0), (0, 1.3)].map { gauche ? p(x + $0.0, y, z + $0.1) : p(x, y + $0.0, z + $0.1) } + (0...12).map { (i: Int) -> CGPoint in let a: CGFloat = CGFloat.pi * (1 - CGFloat(i) / 12), c: CGFloat = 0.45 + 0.45 * cos(a), h: CGFloat = 1.3 + 0.45 * sin(a); return gauche ? p(x + c, y, z + h) : p(x, y + c, z + h) } + [gauche ? p(x + 0.9, y, z) : p(x, y + 0.9, z)]
            t += [Trace(forme: .ligne(q + [q[0]]), encre: .papier)] + Trace.gris(gauche ? 0.9 : 0.1, .ligne(q + [q[0]])) + Trace.traits(.ligne(q + [q[0]]))
        }
        // Du fond vers l'avant.
        boite(-4, -4, 0, 2.4, 2.4, 10.2); arche(-3.3, -1.6, 7.6, gauche: true); arche(-1.6, -3.3, 7.6, gauche: false)
        boite(-1.6, -4, 0, 5.6, 2, 5); arche(0, -2, 2.6, gauche: true); arche(2, -2, 2.6, gauche: true); arche(4, -3.5, 2.6, gauche: false)
        for i in 0..<6 { boite(-1.6 + CGFloat(i) * 0.5, -4, 5, 0.5, 1.1, 3 - CGFloat(i) * 0.5) }
        boite(-4, -1.6, 0, 2, 5.6, 4); arche(-2, 0.4, 1.4, gauche: false); arche(-2, 2.2, 1.4, gauche: false); arche(-3.5, 4, 1.4, gauche: true)
        for i in 0..<8 { boite(-2, -1.6 + CGFloat(i) * 0.5, 0, 1.4, 0.5, 4 - CGFloat(i) * 0.5) }
        boite(1.6, 1.2, 0, 1.6, 1.6, 2.6); boite(1.35, 0.95, 2.6, 2.1, 2.1, 0.35)
        t += Trace.pleine(.rond(p(2.4, 2, 3.9).x, p(2.4, 2, 3.9).y, 35, 35)) + Trace.gris(0.55, .ombreBoule(p(2.4, 2, 3.9), rayon: 34, angle: 0.4, bord: 0.2))
        return t
    }()
}
